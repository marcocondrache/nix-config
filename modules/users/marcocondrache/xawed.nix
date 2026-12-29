{ config, ... }:
let
  inherit (config) meta;
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.darwin.xawed.home-manager.users.marcocondrache =
    {
      config,
      pkgs,
      ...
    }:
    let
      inherit (meta.users.${config.home.username}) gpgSocketDir;
      vm = host: {
        HostName = meta.hosts.${host}.hostName;
        IdentityFile = "~/.ssh/id_devbox";
        IdentitiesOnly = true;
        IdentityAgent = "none";
      };
      devbox = vm "devbox";
      gammabox = vm "gammabox";
      cloudbox = vm "cloudbox";
      sandbox = vm "sandbox";
      vmpal = pkgs.writeShellScriptBin "vmpal" ''
        exec /Applications/VMPal.app/Contents/Helpers/VMPalMachine.app/Contents/MacOS/VMPalMachine --cli "$@"
      '';
    in
    {
      home.packages = [ vmpal ];

      imports = with homeManager; [
        macos
        xdg
        yubikey
        zed
      ];

      programs.git.package = pkgs.git;

      services.gpg-agent.sshKeys = [ "8A4248ED29B2E49BEA8D6D2560CD3EBBEADCE11D" ];

      programs.ssh.settings.devbox = devbox;
      programs.ssh.settings.gammabox = gammabox;
      programs.ssh.settings.cloudbox = cloudbox;
      programs.ssh.settings.sandbox = sandbox;

      # The VM has one path per forwarded socket and the last connection to bind it
      # wins, so only the launchd agent below may use this alias
      programs.ssh.settings.devbox-gpg = devbox // {
        ControlMaster = "no";
        ControlPath = "none";
        ExitOnForwardFailure = true;
        RemoteForward = [
          "${gpgSocketDir}/S.gpg-agent ${config.programs.gpg.homedir}/S.gpg-agent.extra"
          "${gpgSocketDir}/S.gpg-agent.ssh ${config.programs.gpg.homedir}/S.gpg-agent.ssh"
        ];
      };

      launchd.agents.devbox-gpg = {
        enable = true;
        config = {
          ProgramArguments = [
            "${config.programs.ssh.package}/bin/ssh"
            "-N"
            "devbox-gpg"
          ];
          RunAtLoad = true;
          KeepAlive = true;
          ThrottleInterval = 10;
          StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/devbox-gpg.log";
        };
      };

      programs.ssh.settings.danfoss = devbox // {
        User = "danfoss";
      };

      # Apps that connect by hostname skip the aliases and would log in with the
      # YubiKey, which is much slower
      programs.ssh.settings.${meta.hosts.devbox.hostName} = devbox;
      programs.ssh.settings.${meta.hosts.gammabox.hostName} = gammabox;
    };
}

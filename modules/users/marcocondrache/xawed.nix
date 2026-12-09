{ inputs, config, ... }:
let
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
      devboxGnupgDir =
        dirOf
          inputs.self.nixosConfigurations.devbox.config.home-manager.users.${config.home.username}.home.sessionVariables.SSH_AUTH_SOCK;
      vmpal = pkgs.writeShellScriptBin "vmpal" ''
        exec /Applications/VMPal.app/Contents/Helpers/VMPalMachine.app/Contents/MacOS/VMPalMachine --cli "$@"
      '';
    in
    {
      home.packages = [
        vmpal
        pkgs.eza
        pkgs.ripgrep
      ];

      programs.git.package = pkgs.git;

      xdg.enable = true;
      home.preferXdgDirectories = true;

      imports = with homeManager; [
        macos
        yubikey
        zed
      ];

      programs.ssh.settings.devbox = {
        HostName = "devbox.local";
        IdentityFile = "~/.ssh/id_devbox";
        IdentitiesOnly = true;
        IdentityAgent = "none";
        RemoteForward = [
          "${devboxGnupgDir}/S.gpg-agent ${config.programs.gpg.homedir}/S.gpg-agent.extra"
          "${devboxGnupgDir}/S.gpg-agent.ssh ${config.programs.gpg.homedir}/S.gpg-agent.ssh"
        ];
      };

      programs.ssh.settings.danfoss = {
        HostName = "devbox.local";
        User = "danfoss";
        IdentityFile = "~/.ssh/id_devbox";
        IdentitiesOnly = true;
        IdentityAgent = "none";
      };
    };
}

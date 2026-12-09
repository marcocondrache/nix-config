{ config, ... }:
let
  inherit (config) meta;
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.devbox.home-manager.users.marcocondrache =
    { config, ... }:
    let
      forwardedGpgAgentSsh = "${meta.users.${config.home.username}.gpgSocketDir}/S.gpg-agent.ssh";
    in
    {
      imports = [ homeManager.devbox ];

      sops.defaultSopsFile = ./secrets.yaml;

      programs.gpg.settings.no-autostart = true;
      systemd.user.tmpfiles.rules = [ "d %t/gnupg 0700 - - -" ];
      home.sessionVariables.SSH_AUTH_SOCK = forwardedGpgAgentSsh;
      systemd.user.sessionVariables.SSH_AUTH_SOCK = forwardedGpgAgentSsh;
    };
}

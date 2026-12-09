{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.devbox.home-manager.users.marcocondrache =
    { config, osConfig, ... }:
    let
      forwardedGpgAgentSsh = "/run/user/${
        toString osConfig.users.users.${config.home.username}.uid
      }/gnupg/S.gpg-agent.ssh";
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

{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.devbox.home-manager.users.marcocondrache =
    {
      pkgs,
      config,
      osConfig,
      ...
    }:
    let
      forwardedGpgAgentSsh = "/run/user/${
        toString osConfig.users.users.${config.home.username}.uid
      }/gnupg/S.gpg-agent.ssh";
    in
    {
      imports = with homeManager; [
        atuin
        claude-code
        delta
        docker
        fzf
        gh
        mergiraf
        mise
        packages
        rex
        sops
        xdg
        zoxide
      ];

      # mise compiles from source on NixOS by default; nix-ld runs its prebuilt binaries
      programs.mise.globalConfig.settings.all_compile = false;

      home.packages = with pkgs; [
        # rustup and cargo need a cc to link; macOS gets one from Xcode
        gcc
        # mise installs cargo: tools as prebuilt binaries when this is on PATH
        cargo-binstall
      ];

      sops.defaultSopsFile = ./secrets.yaml;

      services.rex.enable = true;

      programs.gpg.settings.no-autostart = true;
      systemd.user.tmpfiles.rules = [ "d %t/gnupg 0700 - - -" ];
      home.sessionVariables.SSH_AUTH_SOCK = forwardedGpgAgentSsh;
      systemd.user.sessionVariables.SSH_AUTH_SOCK = forwardedGpgAgentSsh;
    };
}

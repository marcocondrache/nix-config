{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.homeManager.devbox =
    { pkgs, config, ... }:
    {
      imports = with homeManager; [
        atuin
        claude-code
        diff
        docker
        fzf
        gh
        mergiraf
        mise
        packages
        rex
        rust
        t3code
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

      # Only fish reads home.sessionVariables; agents and their bash children get
      # their environment from the systemd user manager
      systemd.user.sessionVariables = config.home.sessionVariables;

      services.rex.enable = true;
    };
}

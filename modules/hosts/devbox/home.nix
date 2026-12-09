{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.homeManager.devbox =
    { pkgs, ... }:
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

      services.rex.enable = true;
    };
}

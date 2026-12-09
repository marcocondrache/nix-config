let
  system = {
    programs.fish = {
      enable = true;
      useBabelfish = true;
      vendor = {
        completions.enable = true;
        config.enable = true;
        functions.enable = true;
      };
    };
  };
in
{
  flake.modules.nixos.base = system;
  flake.modules.darwin.base = system;

  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        eza
        ripgrep
      ];

      programs.fish = {
        enable = true;
        generateCompletions = false;

        shellAbbrs = {
          g = "git";
          ls = "eza";
          ll = "eza -la";
          grep = "rg";
        };

        functions = {
          fish_greeting = "";
        };
      };
    };
}

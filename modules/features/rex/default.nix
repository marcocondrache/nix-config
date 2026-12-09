{ inputs, ... }:
{
  flake.modules.homeManager.rex =
    { lib, ... }:
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      programs.rex = {
        enable = true;
        config = ./init.lua;
      };

      # nix-darwin resets PATH on shell start, dropping the rex bin dir Rex prepends
      programs.fish.interactiveShellInit = lib.mkOrder 2000 ''
        if test -n "$REX_BIN_DIR"
            set -gx PATH $REX_BIN_DIR (string match -v -- $REX_BIN_DIR $PATH)
        end
      '';
    };
}

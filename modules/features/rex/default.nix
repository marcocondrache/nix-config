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

      # NixOS's setEnvironment.fish resets PATH in shells the rex service spawns,
      # since its systemd environment lacks __NIXOS_SET_ENVIRONMENT_DONE; this
      # puts back the bin dir Rex prepends
      programs.fish.interactiveShellInit = lib.mkOrder 2000 ''
        if test -n "$REX_BIN_DIR"
            set -gx PATH $REX_BIN_DIR (string match -v -- $REX_BIN_DIR $PATH)
        end
      '';
    };
}

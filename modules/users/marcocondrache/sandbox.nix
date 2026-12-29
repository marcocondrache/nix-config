{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.sandbox.home-manager.users.marcocondrache =
    { pkgs, ... }:
    {
      imports = with homeManager; [
        always-on
        dev-vm
      ];

      services.t3code.port = 3773;

      # The defaults follow the disk size and only fit the builds of two or three
      # worktrees, so agents working at the same time would evict each other's
      xdg.configFile."mbx/config.toml".source = (pkgs.formats.toml { }).generate "mbx-config.toml" {
        gc.max_total_size = "75GiB";
      };
    };
}

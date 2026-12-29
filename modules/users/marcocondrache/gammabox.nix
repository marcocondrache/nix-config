{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.gammabox.home-manager.users.marcocondrache =
    { pkgs, ... }:
    {
      imports = with homeManager; [
        always-on
        dev-vm
      ];

      xdg.configFile."mbx/config.toml".source = (pkgs.formats.toml { }).generate "mbx-config.toml" {
        gc.max_total_size = "30GiB";
      };

      services.t3code = {
        port = 3773;
        lan = true;
      };
    };
}

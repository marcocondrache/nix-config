{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.hivebox.home-manager.users.marcocondrache =
    { pkgs, ... }:
    {
      imports = with homeManager; [
        dev-vm
        vm-identity
      ];

      xdg.configFile."mbx/config.toml".source = (pkgs.formats.toml { }).generate "mbx-config.toml" {
        gc.max_total_size = "60GiB";
      };

      services.t3code = {
        port = 3773;
        lan = true;
      };
    };
}

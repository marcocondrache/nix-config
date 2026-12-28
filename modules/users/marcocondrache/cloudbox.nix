{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.cloudbox.home-manager.users.marcocondrache = {
    imports = with homeManager; [
      dev-vm
      vm-identity
    ];

    services.t3code.port = 3773;
  };
}

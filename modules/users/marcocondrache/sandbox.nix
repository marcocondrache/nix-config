{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.sandbox.home-manager.users.marcocondrache = {
    imports = with homeManager; [
      always-on
      dev-vm
    ];

    services.t3code.port = 3773;
  };
}

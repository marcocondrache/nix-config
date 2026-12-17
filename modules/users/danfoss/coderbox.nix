{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.coderbox.home-manager.users.danfoss.imports = with homeManager; [
    danfoss
    nh
  ];
}

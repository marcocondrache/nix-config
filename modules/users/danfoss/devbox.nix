{ config, ... }:
{
  flake.modules.nixos.devbox.home-manager.users.danfoss.imports = [
    config.flake.modules.homeManager.danfoss
  ];
}

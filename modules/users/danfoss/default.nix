{ config, ... }:
let
  inherit (config) meta;
in
{
  meta.users.danfoss.uid = 1001;

  flake.modules.nixos.danfoss =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      users.users.danfoss = {
        isNormalUser = true;
        inherit (meta.users.danfoss) uid;
        shell = pkgs.fish;
        extraGroups = lib.optional config.virtualisation.docker.enable "docker";
        openssh.authorizedKeys.keyFiles = [ ../marcocondrache/devbox.pub ];
        linger = true;
      };
    };
}

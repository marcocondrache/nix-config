{
  lib,
  pkgs,
  config,
  ...
}:
{
  users.users.danfoss = {
    isNormalUser = true;
    uid = 1001;
    shell = pkgs.fish;
    extraGroups = lib.optional config.virtualisation.docker.enable "docker";
    openssh.authorizedKeys.keyFiles = [ ../../../../home/marcocondrache/devbox.pub ];
    linger = true;
  };

  home-manager.users.danfoss = import ../../../../home/danfoss/${config.networking.hostName}.nix;
}

{ config, ... }:
let
  inherit (config.flake.modules) homeManager;

  home = {
    home-manager.users.marcocondrache.imports = [ homeManager.marcocondrache ];
  };
in
{
  flake.modules.homeManager.marcocondrache = {
    imports = with homeManager; [
      git
      gpg
      nh
      ssh
    ];
  };

  flake.modules.nixos.marcocondrache =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      imports = [ home ];

      users.users.marcocondrache = {
        isNormalUser = true;
        uid = 1000;
        shell = pkgs.fish;
        extraGroups = [ "wheel" ] ++ lib.optional config.virtualisation.docker.enable "docker";
        openssh.authorizedKeys.keyFiles = [
          ./ssh.pub
          ./devbox.pub
        ];
        linger = true;
      };
    };

  flake.modules.darwin.marcocondrache =
    { lib, pkgs, ... }:
    {
      imports = [ home ];

      users.users.marcocondrache = {
        name = "marcocondrache";
        home = lib.mkDefault "/Users/marcocondrache";
        shell = pkgs.fish;
      };

      system.primaryUser = "marcocondrache";
    };
}

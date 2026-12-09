{ config, ... }:
let
  inherit (config) meta;
  inherit (config.flake.modules) homeManager;

  home = {
    home-manager.users.marcocondrache.imports = [ homeManager.marcocondrache ];
  };
in
{
  flake.modules.homeManager.marcocondrache =
    { config, ... }:
    {
      imports = with homeManager; [
        git
        gpg
        nh
        ssh
      ];

      programs.git = {
        signing = {
          key = "0x209101AD5F0E04C6";
          format = "openpgp";
          signer = "${config.programs.gpg.package}/bin/gpg2";
        };
        settings.user = {
          name = "Marco Mihai Condrache";
          email = "52580954+marcocondrache@users.noreply.github.com";
        };
      };

      programs.gpg.publicKeys = [
        {
          source = ./pgp.asc;
          trust = 5;
        }
      ];

      programs.ssh.settings."github.com" = {
        IdentitiesOnly = true;
        IdentityFile = "${./ssh.pub}";
      };
    };

  meta.users.marcocondrache.uid = 1000;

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
        inherit (meta.users.marcocondrache) uid;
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

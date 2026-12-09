{ inputs, config, ... }:
let
  inherit (config.flake.modules) homeManager;

  system =
    { pkgs, ... }:
    {
      documentation.enable = false;

      time.timeZone = "Europe/Rome";

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        sharedModules = [ homeManager.base ];
      };

      environment.shells = [ pkgs.fish ];
    };
in
{
  flake.modules.nixos.base = {
    imports = [
      inputs.home-manager.nixosModules.home-manager
      system
    ];
  };

  flake.modules.darwin.base = {
    imports = [
      inputs.home-manager.darwinModules.home-manager
      system
    ];
  };
}

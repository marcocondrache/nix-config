{
  inputs,
  self,
  config,
  ...
}:
let
  inherit (config.flake.modules) homeManager;

  system =
    { pkgs, ... }:
    {
      documentation.enable = false;

      system.configurationRevision = self.rev or self.dirtyRev or null;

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

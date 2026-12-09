# Each user picks its own sops.defaultSopsFile
{ inputs, ... }:
{
  flake.modules.homeManager.sops =
    { config, ... }:
    {
      imports = [ inputs.sops-nix.homeManagerModules.sops ];

      sops = {
        age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
        defaultSymlinkPath = "${config.home.homeDirectory}/.secrets";
      };
    };
}

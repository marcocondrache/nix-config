{ lib, pkgs, ... }:
let
  paths = import ./paths.nix;
in
{
  options.programs = lib.mapAttrs (name: _: {
    managedSettings = lib.mkOption {
      inherit (pkgs.formats.json { }) type;
      default = { };
      description = "Settings installed as ${name}'s system-wide managed policy.";
    };
  }) paths;
}

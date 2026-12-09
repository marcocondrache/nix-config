let
  # Relative to /etc
  paths = {
    claude-code = "claude-code/managed-settings.json";
    antigravity = "antigravity/admin_settings.json";
  };

  option =
    { lib, pkgs, ... }:
    {
      options.programs = lib.mapAttrs (name: _: {
        managedSettings = lib.mkOption {
          inherit (pkgs.formats.json { }) type;
          default = { };
          description = "Settings installed as ${name}'s system-wide managed policy.";
        };
      }) paths;
    };
in
{
  flake.modules.nixos.base =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      users = lib.attrValues config.home-manager.users;
      settingsOf = name: config.programs.${name}.managedSettings;
    in
    {
      imports = [ option ];

      home-manager.sharedModules = [ option ];

      programs = lib.mapAttrs (name: _: {
        managedSettings = lib.mkMerge (map (user: user.programs.${name}.managedSettings) users);
      }) paths;

      environment.etc = lib.mapAttrs' (
        name: path:
        lib.nameValuePair path {
          source = (pkgs.formats.json { }).generate "${name}-managed-settings.json" (settingsOf name);
        }
      ) (lib.filterAttrs (name: _: settingsOf name != { }) paths);
    };
}

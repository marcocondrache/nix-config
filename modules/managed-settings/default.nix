{
  lib,
  pkgs,
  config,
  ...
}:
let
  paths = import ./paths.nix;
  users = lib.attrValues config.home-manager.users;
  settingsOf = name: config.programs.${name}.managedSettings;
in
{
  imports = [ ./option.nix ];

  home-manager.sharedModules = [ ./option.nix ];

  programs = lib.mapAttrs (name: _: {
    managedSettings = lib.mkMerge (map (user: user.programs.${name}.managedSettings) users);
  }) paths;

  environment.etc = lib.mapAttrs' (
    name: path:
    lib.nameValuePair path {
      source = (pkgs.formats.json { }).generate "${name}-managed-settings.json" (settingsOf name);
    }
  ) (lib.filterAttrs (name: _: settingsOf name != { }) paths);
}

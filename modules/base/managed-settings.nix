let
  # Not under programs.claude-code, where home-manager could add its own option
  option =
    { lib, pkgs, ... }:
    {
      options.managedSettings.claude-code = lib.mkOption {
        inherit (pkgs.formats.json { }) type;
        default = { };
        description = "Settings installed as Claude Code's system-wide managed policy.";
      };
    };

  system =
    { lib, config, ... }:
    {
      imports = [ option ];

      home-manager.sharedModules = [ option ];

      managedSettings.claude-code = lib.mkMerge (
        map (user: user.managedSettings.claude-code) (lib.attrValues config.home-manager.users)
      );
    };

  generate = pkgs: (pkgs.formats.json { }).generate "claude-code-managed-settings.json";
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
      settings = config.managedSettings.claude-code;
    in
    {
      imports = [ system ];

      environment.etc = lib.mkIf (settings != { }) {
        "claude-code/managed-settings.json".source = generate pkgs settings;
      };
    };

  flake.modules.darwin.base =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      settings = config.managedSettings.claude-code;
      dropIn = lib.escapeShellArg "/Library/Application Support/ClaudeCode/managed-settings.d/50-nix.json";
    in
    {
      imports = [ system ];

      # environment.etc only reaches /etc. Copied because Claude Code warns about
      # links that leave the directory.
      system.activationScripts.postActivation.text =
        if settings == { } then
          "rm -f ${dropIn}"
        else
          "${lib.getExe' pkgs.coreutils "install"} -D -m 0644 ${generate pkgs settings} ${dropIn}";
    };
}

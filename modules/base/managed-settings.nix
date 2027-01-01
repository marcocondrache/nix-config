let
  # Keep these separate from Home Manager’s programs options.
  option =
    { lib, pkgs, ... }:
    {
      options.managedSettings = {
        claude-code = lib.mkOption {
          inherit (pkgs.formats.json { }) type;
          default = { };
          description = "Settings installed as Claude Code's system-wide managed policy.";
        };
        codex = lib.mkOption {
          inherit (pkgs.formats.toml { }) type;
          default = { };
          description = "System-wide Codex requirements.toml constraints.";
        };
        antigravity = lib.mkOption {
          inherit (pkgs.formats.json { }) type;
          default = { };
          description = "Antigravity CLI settings passed by the interactive agy alias. Users can bypass the alias.";
        };
        grok = lib.mkOption {
          inherit (pkgs.formats.toml { }) type;
          default = { };
          description = "System-wide Grok Build managed_config.toml defaults.";
        };
      };
    };

  system =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    let
      settings = config.managedSettings;
      users = lib.attrValues config.home-manager.users;
    in
    {
      imports = [ option ];

      home-manager.sharedModules = [
        option
        {
          # agy rewrites its own settings.json on startup.
          home.shellAliases.agy = lib.mkIf (
            settings.antigravity != { }
          ) "agy --settings /etc/antigravity/settings.json";
        }
      ];

      managedSettings = lib.mkMerge (map (user: user.managedSettings) users);

      environment.etc = {
        "codex/requirements.toml" = lib.mkIf (settings.codex != { }) {
          source = (pkgs.formats.toml { }).generate "requirements.toml" settings.codex;
        };
        "antigravity/settings.json" = lib.mkIf (settings.antigravity != { }) {
          source = (pkgs.formats.json { }).generate "antigravity-settings.json" settings.antigravity;
        };
        "grok/managed_config.toml" = lib.mkIf (settings.grok != { }) {
          source = (pkgs.formats.toml { }).generate "grok-managed-config.toml" settings.grok;
        };
      };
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

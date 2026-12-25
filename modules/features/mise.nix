{
  flake.modules.homeManager.mise =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      shims = "${config.xdg.dataHome}/mise/shims";
    in
    {
      home.sessionPath = [ shims ];

      programs.mise = {
        enable = true;
        # Installed outside Nix on the personal user so that it can update itself
        package = lib.mkDefault null;
        enableBashIntegration = false;
        enableZshIntegration = false;
        enableFishIntegration = false;
        enableNushellIntegration = false;
        mutableSettings = true;

        globalConfig = {
          settings = {
            experimental = true;
            not_found_auto_install = false;
            github = {
              credential_command = "${lib.getExe pkgs.gh} auth token";
            };
          };

          tools = {
            bun = "latest";
            claude = "latest";
            fnox = "latest";
            sofka = "latest";
          };
        };
      };

      programs.fish.shellAbbrs = {
        m = "mise";
        k = "sofka";
      };

      programs.fish.interactiveShellInit = lib.mkAfter ''
        if command -q mise
          mise activate fish | source
          # Activation removes them while not_found_auto_install is off
          set -gxa PATH ${shims}
        end
      '';
    };
}

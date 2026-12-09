{
  flake.modules.homeManager.xdg =
    { config, ... }:
    let
      inherit (config.xdg) cacheHome configHome dataHome;
    in
    {
      xdg.enable = true;
      home.preferXdgDirectories = true;

      home.sessionVariables = {
        CARGO_HOME = "${dataHome}/cargo";
        RUSTUP_HOME = "${dataHome}/rustup";
        GOPATH = "${dataHome}/go";
        NPM_CONFIG_CACHE = "${cacheHome}/npm";
        BUN_INSTALL = "${dataHome}/bun";
        BUN_INSTALL_CACHE_DIR = "${cacheHome}/bun";
        AZURE_CONFIG_DIR = "${configHome}/azure";
        KUBECACHEDIR = "${cacheHome}/kube";
      };
    };
}

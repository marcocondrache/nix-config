{
  flake.modules.homeManager.macos =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.mole-cleaner ];
    };
}

{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        gnumake
        curlFull
        tailspin
        coreutils
        btop

        jq
        fd
        yq-go

        nixd
        nixfmt

        git-absorb
      ];
    };
}

{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        gnumake
        curlFull
        tailspin
        coreutils

        jq
        fd
        yq-go

        nixd
        nixfmt

        git-absorb
      ];
    };
}

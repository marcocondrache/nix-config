# T3 Code installs itself; this only holds what it needs from the system
{
  flake.modules.nixos.t3code =
    { pkgs, ... }:
    {
      # For its prebuilt chrome-headless-shell
      programs.nix-ld.libraries = with pkgs; [
        alsa-lib
        at-spi2-core
        dbus
        expat
        glib
        libgbm
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        nspr
        nss
      ];

      # Update locks; the first user to create it would lock the others out
      systemd.tmpfiles.rules = [ "d /tmp/t3code-provider-updates 1777 root root -" ];
    };
}

{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
  natInterface = "enp0s1";
in
{
  meta.hosts.devbox.hostName = "devbox.local";

  flake.nixosConfigurations.devbox = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.devbox ];
  };

  flake.modules.nixos.devbox = { pkgs, ... }: {
    imports = with nixos; [
      base
      marcocondrache
      danfoss
    ];

    nixpkgs.hostPlatform = "aarch64-linux";
    networking.hostName = "devbox";

    services.avahi = {
      enable = true;
      nssmdns4 = true;
      # Rotating IPv6 privacy addresses go stale in the Mac's mDNS cache
      settings.server.use-ipv6 = false;
      settings.publish = {
        disable-publishing = false;
        publish-addresses = true;
      };
    };

    # Clients prefer ChaCha20, which is half as fast here as AES in hardware
    services.openssh.settings.Ciphers = [
      "aes128-gcm@openssh.com"
      "aes256-gcm@openssh.com"
      "aes256-ctr"
      "aes128-ctr"
    ];

    networking.firewall.trustedInterfaces = [ natInterface ];

    # T3 Code downloads a prebuilt chrome-headless-shell for its browser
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

    # T3 Code keeps its update locks here, and the first user to create it would
    # lock the other one out
    systemd.tmpfiles.rules = [ "d /tmp/t3code-provider-updates 1777 root root -" ];

    virtualisation.docker = {
      enable = true;
      enableOnBoot = false;
      autoPrune.enable = true;
    };

    zramSwap = {
      enable = true;
      memoryPercent = 100;
    };

    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
    };

    systemd.oomd.enableUserSlices = true;

    nix.settings.max-jobs = 4;

    system.stateVersion = "26.11";
  };
}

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

  flake.modules.nixos.devbox = {
    imports = with nixos; [
      base
      dev-vm
      disko-vm
      marcocondrache
      danfoss
      t3code
    ];

    nixpkgs.hostPlatform = "aarch64-linux";
    networking.hostName = "devbox";

    boot.initrd.availableKernelModules = [
      "xhci_pci"
      "usbhid"
      "usb_storage"
    ];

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

    networking.firewall.trustedInterfaces = [ natInterface ];

    system.stateVersion = "26.11";
  };
}

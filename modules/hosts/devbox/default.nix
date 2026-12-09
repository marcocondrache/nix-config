{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
  utmNatInterface = "enp0s1";
in
{
  flake.nixosConfigurations.devbox = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.devbox ];
  };

  flake.modules.nixos.devbox = {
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

    networking.firewall.trustedInterfaces = [ utmNatInterface ];

    virtualisation.docker = {
      enable = true;
      autoPrune.enable = true;
    };

    zramSwap.enable = true;

    system.stateVersion = "26.11";
  };
}

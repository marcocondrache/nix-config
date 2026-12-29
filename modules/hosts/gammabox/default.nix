{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  meta.hosts.gammabox.hostName = "gammabox.labx.internal";

  flake.nixosConfigurations.gammabox = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.gammabox ];
  };

  flake.modules.nixos.gammabox = {
    imports = with nixos; [
      always-on
      base
      dev-vm
      disko-vm
      impermanence
      marcocondrache
      t3code
      tailscale
    ];

    nixpkgs.hostPlatform = "x86_64-linux";
    networking.hostName = "gammabox";

    networking.firewall.allowedTCPPorts = [ 3773 ];

    # Talos reads the VM's addresses from it
    services.qemuGuest.enable = true;

    system.stateVersion = "26.11";
  };
}

{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  meta.hosts.hivebox.hostName = "hivebox.labx.internal";

  flake.nixosConfigurations.hivebox = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.hivebox ];
  };

  flake.modules.nixos.hivebox = {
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
    networking.hostName = "hivebox";

    networking.firewall.allowedTCPPorts = [ 3773 ];

    # Talos reads the VM's addresses from it
    services.qemuGuest.enable = true;

    system.stateVersion = "26.11";
  };
}

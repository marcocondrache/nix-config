{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  # Its Tailscale name, so the public address stays out of this repository
  meta.hosts.cloudbox.hostName = "cloudbox";

  flake.nixosConfigurations.cloudbox = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.cloudbox ];
  };

  flake.modules.nixos.cloudbox = {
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

    nixpkgs.hostPlatform = "aarch64-linux";
    networking.hostName = "cloudbox";

    disko.devices.disk.main.device = "/dev/sda";

    boot.kernelParams = [
      "console=tty0"
      "console=ttyAMA0,115200"
    ];

    system.stateVersion = "26.11";
  };
}

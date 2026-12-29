{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  # Its Tailscale name, so the public address stays out of this repository
  meta.hosts.sandbox.hostName = "sandbox";

  flake.nixosConfigurations.sandbox = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.sandbox ];
  };

  flake.modules.nixos.sandbox =
    { lib, ... }:
    {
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
      networking.hostName = "sandbox";

      # The VM boots with BIOS, which systemd-boot doesn't support
      disko.devices.disk.main.content.partitions.bios = {
        size = "1M";
        type = "EF02";
      };

      boot.loader = {
        systemd-boot.enable = lib.mkForce false;
        efi.canTouchEfiVariables = lib.mkForce false;
        grub.enable = true;
      };

      system.stateVersion = "26.11";
    };
}

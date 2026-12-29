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
    { lib, pkgs, ... }:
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

      # Ephemeral build and test files stay in RAM instead of hitting compressed btrfs
      boot.tmp = {
        useTmpfs = true;
        tmpfsSize = "50%";
      };

      # With 48 GiB of RAM, dev-vm's swappiness pushes live processes into zram
      # instead of reclaiming clean page cache; also keep dentry/inode caches warm
      boot.kernel.sysctl = {
        "vm.swappiness" = lib.mkForce 10;
        "vm.vfs_cache_pressure" = 50;
      };

      nix.settings = {
        max-jobs = lib.mkForce "auto";
        download-buffer-size = lib.mkForce 536870912;
      };

      # The provider sends no router advertisements, and the address stays out of this repository
      systemd.services.public-ipv6 = {
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        before = [ "tailscaled.service" ];
        unitConfig.ConditionPathExists = "/persist/etc/public-ipv6";
        path = [ pkgs.iproute2 ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          ip -6 address replace "$(< /persist/etc/public-ipv6)" dev enp1s0
          ip -6 route replace default via fe80::1 dev enp1s0
        '';
      };

      system.stateVersion = "26.11";
    };
}

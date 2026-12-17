{
  flake.modules.nixos.dev-vm = {
    # Clients prefer ChaCha20, which is half as fast here as AES in hardware
    services.openssh.settings.Ciphers = [
      "aes128-gcm@openssh.com"
      "aes256-gcm@openssh.com"
      "aes256-ctr"
      "aes128-ctr"
    ];

    virtualisation.docker = {
      enable = true;
      enableOnBoot = false;
      autoPrune.enable = true;
    };

    # Otherwise dhcpcd gives containers' veths link-local addresses
    networking.dhcpcd.denyInterfaces = [
      "veth*"
      "docker*"
      "br-*"
    ];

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
  };
}

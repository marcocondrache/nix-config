{ inputs, ... }:
{
  flake.modules.nixos.dev-vm =
    { modulesPath, ... }:
    {
      imports = [
        (modulesPath + "/profiles/qemu-guest.nix")
        inputs.disko.nixosModules.disko
      ];

      boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };

      disko.devices.disk.main = {
        type = "disk";
        device = "/dev/vda";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };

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

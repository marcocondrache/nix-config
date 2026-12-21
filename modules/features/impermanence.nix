# The root filesystem starts empty on every boot. Each feature lists the state it keeps
# under environment.persistence, which does nothing on hosts without this aspect
{ inputs, ... }:
{
  flake.modules.nixos.base =
    { lib, ... }:
    {
      imports = [ inputs.impermanence.nixosModules.impermanence ];

      environment.persistence."/persist".enable = lib.mkDefault false;
    };

  flake.modules.nixos.impermanence =
    { config, utils, ... }:
    let
      disk = config.fileSystems."/".device;
      diskUnit = "${utils.escapeSystemdPath disk}.device";

      subvolume = mountpoint: {
        inherit mountpoint;
        mountOptions = [ "compress=zstd" ];
      };
    in
    {
      disko.devices.disk.main.content.partitions.root.content = {
        type = "btrfs";
        subvolumes = {
          "/root" = subvolume "/";
          "/nix" = subvolume "/nix";
          "/home" = subvolume "/home";
          "/persist" = subvolume "/persist";
        };
      };

      boot.initrd.systemd.services.wipe-root = {
        wantedBy = [ "initrd.target" ];
        requires = [ diskUnit ];
        after = [ diskUnit ];
        before = [ "sysroot.mount" ];
        unitConfig.DefaultDependencies = false;
        serviceConfig.Type = "oneshot";
        script = ''
          mkdir -p /btrfs
          mount -t btrfs -o subvol=/ ${disk} /btrfs
          # Missing if the previous boot stopped between these two commands
          [[ ! -e /btrfs/root ]] || btrfs subvolume delete -R /btrfs/root
          btrfs subvolume create /btrfs/root
          umount /btrfs
        '';
      };

      fileSystems."/persist".neededForBoot = true;

      environment.persistence."/persist" = {
        enable = true;
        files = [ "/etc/machine-id" ];
        directories = [
          "/var/lib/nixos"
          "/var/lib/systemd"
          "/var/log"
        ];
      };

      services.openssh.hostKeys = [
        {
          type = "ed25519";
          path = "/persist/etc/ssh/ssh_host_ed25519_key";
        }
      ];
    };
}

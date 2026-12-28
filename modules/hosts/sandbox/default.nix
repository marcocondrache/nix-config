# One image for any number of disposable VMs. Each gets its name and Tailscale key from
# a cloud-init (NoCloud) disk, and is replaced rather than updated
{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
  tailscaleKey = "/run/tailscale-auth-key";

  sandbox =
    system:
    inputs.nixpkgs.lib.nixosSystem {
      modules = [
        nixos.sandbox
        { nixpkgs.hostPlatform = system; }
      ];
    };

  images = {
    x86_64-linux = config.flake.nixosConfigurations.sandbox;
    aarch64-linux = config.flake.nixosConfigurations.sandbox-arm;
  };
in
{
  flake.nixosConfigurations = {
    sandbox = sandbox "x86_64-linux";
    sandbox-arm = sandbox "aarch64-linux";
  };

  perSystem =
    { lib, system, ... }:
    {
      # A script rather than a derivation, which would only build on machines with KVM
      apps = lib.optionalAttrs (images ? ${system}) {
        sandbox-image = {
          type = "app";
          program = "${images.${system}.config.system.build.diskoImagesScript}";
          meta.description = "Write the sandbox VM image to the current directory";
        };
      };
    };

  flake.modules.nixos.sandbox =
    {
      lib,
      pkgs,
      modulesPath,
      ...
    }:
    let
      qemu = import (modulesPath + "/../lib/qemu-common.nix") {
        inherit lib;
        inherit (pkgs) stdenv;
      };
    in
    {
      imports = with nixos; [
        base
        dev-vm
        disko-vm
        impermanence
        marcocondrache
        t3code
        tailscale
      ];

      # Left for cloud-init to set
      networking.hostName = "";

      disko = {
        memSize = 4096;
        imageBuilder = {
          name = "sandbox-image";
          imageFormat = "qcow2";
          # The default has one core, which takes too long on hosts without KVM
          qemu = "${qemu.qemuBinary pkgs.qemu_kvm} -smp 8";
          extraRootModules = [
            "btrfs"
            "vfat"
            "nls_cp437"
            "nls_iso8859-1"
          ];
        };
        devices.disk.main = {
          imageName = "sandbox";
          imageSize = "10G";
        };
      };

      boot = {
        growPartition = true;
        kernelParams = [
          "console=tty0"
          "console=${qemu.qemuSerialDevice}"
        ];
        loader.timeout = 0;
      };
      fileSystems."/".autoResize = true;

      # Its state isn't persisted, so it applies all of this again on every boot. With
      # the state kept, it would think the hostname is already set
      services.cloud-init = {
        enable = true;
        settings = {
          datasource_list = [
            "NoCloud"
            "None"
          ];
          cloud_init_modules = [
            "write-files"
            "update_hostname"
          ];
          cloud_config_modules = [ ];
          cloud_final_modules = [ ];
        };
      };

      services.tailscale.authKeyFile = tailscaleKey;
      systemd.services.tailscaled-autoconnect = {
        after = [ "cloud-init.service" ];
        wants = [ "cloud-init.service" ];
        unitConfig.ConditionPathExists = tailscaleKey;
      };

      services.qemuGuest.enable = true;

      system.stateVersion = "26.11";
    };
}

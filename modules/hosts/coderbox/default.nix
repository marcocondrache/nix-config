{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.coderbox = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.coderbox ];
  };

  flake.modules.nixos.coderbox =
    { modulesPath, ... }:
    {
      imports = [
        # Brings its own disk layout and bootloader, and builds the VM image
        (modulesPath + "/virtualisation/kubevirt.nix")
      ]
      ++ (with nixos; [
        base
        dev-vm
        danfoss
        t3code
      ]);

      nixpkgs.hostPlatform = "x86_64-linux";
      networking.hostName = "coderbox";

      # The only user here, so it also has to be able to rebuild the system
      users.users.danfoss.extraGroups = [ "wheel" ];

      system.stateVersion = "26.11";
    };
}

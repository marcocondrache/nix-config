{
  flake.modules.nixos.always-on = {
    system.autoUpgrade = {
      enable = true;
      flake = "github:marcocondrache/nix-config";
      upgrade = false;
      operation = "boot";
      persistent = false;
    };

    systemd.services.nixos-upgrade.unitConfig.SuccessAction = "reboot";
  };
}

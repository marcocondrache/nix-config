{
  flake.modules.nixos.always-on = {
    # `t3 pair --tailscale` edits the Serve config, which only root and the operator may do
    services.tailscale.extraSetFlags = [ "--operator=marcocondrache" ];

    system.autoUpgrade = {
      enable = true;
      flake = "github:marcocondrache/nix-config";
      upgrade = false;
      operation = "boot";
      persistent = false;
    };

    systemd.services.nixos-upgrade.unitConfig.SuccessAction = "reboot";
  };

  flake.modules.homeManager.always-on =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      # The key on this host only signs; pushes use gh's token, which GitHub can limit
      # to chosen repositories
      programs = {
        git = {
          signing = {
            key = lib.mkForce "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
            format = lib.mkForce "ssh";
            signer = lib.mkForce (lib.getExe' pkgs.openssh "ssh-keygen");
          };
          settings.url."https://github.com/".insteadOf = [
            "git@github.com:"
            "ssh://git@github.com/"
          ];
        };

        gh = {
          gitCredentialHelper.enable = lib.mkForce true;
          settings.git_protocol = lib.mkForce "https";
        };
      };
    };
}

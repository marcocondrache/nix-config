{
  flake.modules.nixos.tailscale = {
    services.tailscale = {
      enable = true;
      # `t3 pair --tailscale` edits the Serve config, which only root and the operator may do
      extraSetFlags = [ "--operator=marcocondrache" ];
    };

    environment.persistence."/persist".directories = [ "/var/lib/tailscale" ];
  };
}

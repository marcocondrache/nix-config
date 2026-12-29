{
  flake.modules.nixos.tailscale = {
    services.tailscale.enable = true;

    # The default, cubic, slows down on every lost packet, which hurts on a lossy link
    boot.kernelModules = [ "tcp_bbr" ];
    boot.kernel.sysctl."net.ipv4.tcp_congestion_control" = "bbr";

    environment.persistence."/persist".directories = [ "/var/lib/tailscale" ];
  };
}

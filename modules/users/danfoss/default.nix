{
  flake.modules.nixos.danfoss =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      users.users.danfoss = {
        isNormalUser = true;
        uid = 1001;
        shell = pkgs.fish;
        extraGroups = lib.optional config.virtualisation.docker.enable "docker";
        openssh.authorizedKeys.keyFiles = [ ../marcocondrache/devbox.pub ];
        linger = true;
      };
    };
}

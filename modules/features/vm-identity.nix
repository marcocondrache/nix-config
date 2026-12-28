# For VMs that the YubiKey is not forwarded to
{
  flake.modules.homeManager.vm-identity =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      # The key on the VM only signs; pushes use gh's token, which GitHub can limit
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

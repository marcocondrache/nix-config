{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.hivebox.home-manager.users.marcocondrache =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      imports = [ homeManager.dev-vm ];

      xdg.configFile."sccache/config".source = (pkgs.formats.toml { }).generate "sccache-config.toml" {
        cache.disk.size = 50 * 1024 * 1024 * 1024;
      };

      services.t3code = {
        port = 3773;
        lan = true;
      };

      # Agents push while the Mac and its YubiKey are away. The key on this host only
      # signs; pushes use gh's token, which GitHub can limit to chosen repositories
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

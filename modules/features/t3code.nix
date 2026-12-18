# T3 Code installs itself and owns t3code.service; this only configures it
{
  flake.modules.nixos.t3code =
    { pkgs, ... }:
    {
      # For its prebuilt chrome-headless-shell
      programs.nix-ld.libraries = with pkgs; [
        alsa-lib
        at-spi2-core
        dbus
        expat
        glib
        libgbm
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        nspr
        nss
      ];

      # Update locks; the first user to create it would lock the others out
      systemd.tmpfiles.rules = [ "d /tmp/t3code-provider-updates 1777 root root -" ];

      # Stands in for `t3 service protect`, which can't write to /etc on NixOS
      systemd.slices = {
        user.sliceConfig.MemoryLow = "2G";
        "user-" = {
          overrideStrategy = "asDropin";
          sliceConfig.MemoryLow = "2G";
        };
        system.sliceConfig.MemoryLow = "512M";
      };

      systemd.services = {
        # No OOMScoreAdjust: logins would inherit it
        sshd.serviceConfig.MemoryLow = "256M";
        "user@".serviceConfig = {
          MemoryLow = "2G";
          OOMScoreAdjust = -900;
        };
      };

      systemd.user = {
        # Otherwise inherited from user@'s -900
        settings.Manager.DefaultOOMScoreAdjust = 200;

        slices.app = {
          overrideStrategy = "asDropin";
          sliceConfig.MemoryLow = "1536M";
        };

        units = {
          "init.scope" = {
            overrideStrategy = "asDropin";
            text = ''
              [Scope]
              MemoryLow=256M
            '';
          };
          # systemd.user.services would override PATH
          "t3code.service" = {
            overrideStrategy = "asDropin";
            text = ''
              [Service]
              OOMScoreAdjust=-900
            '';
          };
        };
      };
    };

  flake.modules.homeManager.t3code =
    { lib, config, ... }:
    {
      options.services.t3code = {
        port = lib.mkOption {
          type = lib.types.port;
          description = "Port of the T3 Code server, unique to each user on a host.";
        };

        lan = lib.mkEnableOption "connections to T3 Code from other machines, over plain HTTP";
      };

      config.home.file.".t3/service.env".text = ''
        T3CODE_PORT=${toString config.services.t3code.port}
        T3CODE_LAN=${lib.boolToString config.services.t3code.lan}
        T3CODE_TELEMETRY_ENABLED=false
        T3CODE_ENVIRONMENT_LABEL=${config.home.username}
        T3CODE_TRACE_MAX_FILES=3
      '';
    };
}

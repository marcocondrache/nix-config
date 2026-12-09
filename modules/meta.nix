{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.meta = {
    users = mkOption {
      description = "Facts about each user that more than one host needs.";
      type = types.attrsOf (
        types.submodule (
          { config, ... }:
          {
            options = {
              uid = mkOption { type = types.int; };

              gpgSocketDir = mkOption {
                description = "Where the Mac's forwarded gpg-agent sockets land on NixOS hosts.";
                type = types.str;
                readOnly = true;
                default = "/run/user/${toString config.uid}/gnupg";
              };
            };
          }
        )
      );
      default = { };
    };

    hosts = mkOption {
      description = "Facts about each host that other hosts need to reach it.";
      type = types.attrsOf (
        types.submodule {
          options.hostName = mkOption { type = types.str; };
        }
      );
      default = { };
    };
  };
}

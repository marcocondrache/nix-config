{ config, ... }:
{
  sops = {
    defaultSopsFile = ../marcocondrache/secrets.yaml;
    defaultSymlinkPath = "${config.home.homeDirectory}/.secrets";
  };
}

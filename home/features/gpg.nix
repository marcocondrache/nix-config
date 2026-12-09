{ lib, ... }:
{
  programs.gpg = {
    enable = lib.mkDefault true;
    publicKeys = [
      {
        source = ../marcocondrache/pgp.asc;
        trust = 5;
      }
    ];
  };
}

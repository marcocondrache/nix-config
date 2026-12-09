{
  flake.modules.homeManager.gpg =
    { lib, ... }:
    {
      programs.gpg = {
        enable = lib.mkDefault true;
        publicKeys = [
          {
            source = ../users/marcocondrache/pgp.asc;
            trust = 5;
          }
        ];
      };
    };
}

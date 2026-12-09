{
  flake.modules.homeManager.gpg =
    { ... }:
    {
      programs.gpg = {
        enable = true;
        publicKeys = [
          {
            source = ../users/marcocondrache/pgp.asc;
            trust = 5;
          }
        ];
      };
    };
}

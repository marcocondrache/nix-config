{
  flake.modules.homeManager.gh =
    { pkgs, ... }:
    {
      programs.gh = {
        enable = true;
        gitCredentialHelper.enable = false;

        extensions = [ pkgs.gh-stack ];

        settings = {
          git_protocol = "ssh";
        };
      };

      programs.git.settings.alias = {
        pr = "!gh pr create";
        pra = "!gh pr merge --auto -s -d";
      };
    };
}

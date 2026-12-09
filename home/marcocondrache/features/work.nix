{
  pkgs,
  config,
  lib,
  ...
}:
let
  workEnv = "${config.home.homeDirectory}/Work";
  # git runs ssh from inside the repo
  inWorkEnv = pkgs.writeShellScript "in-work-env" ''
    case "$PWD/" in ${workEnv}/*) exit 0 ;; esac
    exit 1
  '';
  # gh has one global active account, so pick the work one by folder too
  ghWork = pkgs.writeShellScriptBin "gh" ''
    if [ -z "''${GH_TOKEN:-}" ] && ${inWorkEnv}; then
      GH_TOKEN=$(${lib.getExe pkgs.gh} auth token --user marco-condrache_danfoss) && export GH_TOKEN
    fi
    exec ${lib.getExe pkgs.gh} "$@"
  '';
in
{
  home.packages = [
    # The CLI never runs the provisioner, and unfree terraform isn't cached
    (pkgs.coder.override { terraform = pkgs.emptyDirectory; })
  ];

  home.sessionVariables.CODER_SSH_CONFIG_FILE = "${workEnv}/.ssh/coder";

  programs.gh.package = pkgs.symlinkJoin {
    name = "gh-work";
    paths = [
      ghWork
      pkgs.gh
    ];
    meta.mainProgram = "gh";
  };

  sops.secrets."git/work" = { };

  programs.git.includes = [
    {
      condition = "gitdir:${workEnv}/";
      contents = {
        feature.manyFiles = true;
        url."git@github.com:".insteadOf = "https://github.com/";

        gpg = {
          format = "ssh";
          ssh = {
            program = "${config.programs.ssh.package}/bin/ssh-keygen";
            allowedSignersFile = "${workEnv}/.ssh/allowed_signers";
          };
        };
        user.signingKey = "${workEnv}/.ssh/id_work_ed25519.pub";
      };
    }
    {
      condition = "gitdir:${workEnv}/";
      path = config.sops.secrets."git/work".path;
    }
  ];

  programs.ssh = {
    settings = {
      # Remotes stay on github.com so tools that parse them (T3 Code) see GitHub.
      # Must come first so ControlPath wins, and no agent so its personal key isn't offered
      work-github = lib.hm.dag.entryBefore [ "github.com" "*" ] {
        header = "Match host github.com exec ${inWorkEnv}";
        IdentitiesOnly = true;
        IdentityFile = "${workEnv}/.ssh/id_work_ed25519";
        IdentityAgent = "none";
        ControlPath = "~/.ssh/sockets/work-%C";
      };

      "ssh.dev.azure.com vs-ssh.visualstudio.com" = {
        IdentitiesOnly = true;
        IdentityFile = "${../ssh.pub}";
      };

      # A lingering master connection can hold off workspace autostop
      "coder.* *.coder" = {
        ControlPersist = "5m";
      };
    };

    includes = [
      "${workEnv}/.ssh/coder"
    ];
  };
}

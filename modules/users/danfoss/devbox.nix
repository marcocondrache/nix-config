{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.nixos.devbox.home-manager.users.danfoss =
    { pkgs, config, ... }:
    {
      imports = with homeManager; [
        dev-vm
        git
        sops
        ssh
      ];

      services.t3code.port = 3773;

      home = {
        packages = [
          # The CLI never runs the provisioner, and unfree terraform isn't cached
          (pkgs.coder.override { terraform = pkgs.emptyDirectory; })
        ];

        # ~/.ssh/config is read-only, so coder config-ssh writes here instead
        sessionVariables.CODER_SSH_CONFIG_FILE = "${config.home.homeDirectory}/.ssh/coder";
      };

      programs.mise = {
        package = pkgs.mise;
        globalConfig = {
          settings = {
            python.uv_venv_auto = "create|source";
            idiomatic_version_file_enable_tools = [ "node" ];
          };

          tools = {
            java = "temurin-21";
            maven = "3.9.16";
            go = "1.26.0";
            rust = "stable";
            node = "22";
            yarn = "1.22.22";
            uv = "latest";
            python = "latest";
            postgres = "17";

            kubectl = "latest";
            helm = "latest";
            crossplane = "latest";
            vendir = "latest";
            "github:marcocondrache/kubef" = "latest";
            "github:kagent-dev/kagent" = "latest";
            "pipx:azure-cli" = "latest";
            jfrog-cli = "latest";

            cmake = "latest";
            protoc = "latest";
            sqlc = "latest";
            just = "latest";
            taplo = "latest";
            qsv = "latest";
            luau = "latest";
            "github:JohnnyMorganz/luau-lsp" = "1.68.1";
            "npm:@devcontainers/cli" = "latest";
            "cargo:cargo-nextest" = "latest";
            "github:EmbarkStudios/cargo-deny" = "latest";
            "github:rustsec/rustsec".version = "cargo-audit/v0.22.2";
          };
        };
      };

      sops = {
        defaultSopsFile = ./secrets.yaml;
        secrets = {
          "ssh/id_ed25519" = { };
          "git/identity" = { };
          "git/allowed_signers" = { };
          "jfrog/host" = { };
          "jfrog/user" = { };
          "jfrog/password" = { };
          "jfrog/cargo_token" = { };
        };

        # Files rather than env vars, so that non-interactive shells authenticate too
        templates = {
          netrc = {
            path = "${config.home.homeDirectory}/.netrc";
            content = ''
              machine ${config.sops.placeholder."jfrog/host"}
              login ${config.sops.placeholder."jfrog/user"}
              password ${config.sops.placeholder."jfrog/password"}
            '';
          };

          "cargo-credentials.toml" = {
            path = "${config.home.sessionVariables.CARGO_HOME}/credentials.toml";
            # The token already starts with "Bearer "
            content = ''
              [registries.jfrog]
              token = "${config.sops.placeholder."jfrog/cargo_token"}"
            '';
          };
        };
      };

      programs.git = {
        signing = {
          key = config.sops.secrets."ssh/id_ed25519".path;
          format = "ssh";
        };
        settings = {
          user.name = "Marco Mihai Condrache";
          feature.manyFiles = true;
          url."git@github.com:".insteadOf = "https://github.com/";
          gpg.ssh.allowedSignersFile = config.sops.secrets."git/allowed_signers".path;
        };
        includes = [ { path = config.sops.secrets."git/identity".path; } ];
      };

      programs.ssh = {
        settings = {
          "github.com" = {
            IdentitiesOnly = true;
            IdentityFile = config.sops.secrets."ssh/id_ed25519".path;
          };

          # A lingering master connection can hold off workspace autostop
          "coder.* *.coder".ControlPersist = "5m";
        };
        includes = [ "${config.home.homeDirectory}/.ssh/coder" ];
      };
    };
}

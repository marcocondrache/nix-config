{
  lib,
  pkgs,
  config,
  inputs,
  ...
}:
let
  features = ../marcocondrache/features;
in
{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
    inputs.rex.homeManagerModules.default
    (features + "/atuin.nix")
    (features + "/claude-code.nix")
    (features + "/delta.nix")
    (features + "/docker.nix")
    (features + "/fish")
    (features + "/fzf.nix")
    (features + "/gh.nix")
    (features + "/git.nix")
    (features + "/mergiraf.nix")
    (features + "/mise.nix")
    (features + "/packages.nix")
    (features + "/rex.nix")
    (features + "/ssh.nix")
    (features + "/xdg.nix")
    (features + "/zoxide.nix")
  ];

  home = {
    stateVersion = "26.05";
    enableNixpkgsReleaseCheck = false;
    sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];
    file.".hushlogin".text = "";

    packages = [
      # mise compiles from source on NixOS by default; nix-ld runs its prebuilt binaries
      pkgs.gcc
      pkgs.cargo-binstall
      # The CLI never runs the provisioner, and unfree terraform isn't cached
      (pkgs.coder.override { terraform = pkgs.emptyDirectory; })
    ];

    # ~/.ssh/config is read-only, so coder config-ssh writes here instead
    sessionVariables.CODER_SSH_CONFIG_FILE = "${config.home.homeDirectory}/.ssh/coder";
  };

  services.rex.enable = true;

  nix.registry.nixpkgs.flake = inputs.nixpkgs;
  manual.manpages.enable = false;
  programs.home-manager.enable = true;

  programs.mise = {
    package = pkgs.mise;
    globalConfig = {
      settings = {
        all_compile = false;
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

      env._.file = config.sops.secrets."mise/env".path;
    };
  };

  sops = {
    age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
    defaultSopsFile = ./secrets.yaml;
    defaultSymlinkPath = "${config.home.homeDirectory}/.secrets";
    secrets = {
      "ssh/id_ed25519" = { };
      "git/identity" = { };
      "git/allowed_signers" = { };
      "mise/env" = { };
    };
  };

  programs.git = {
    signing = {
      key = lib.mkForce config.sops.secrets."ssh/id_ed25519".path;
      format = lib.mkForce "ssh";
      signer = lib.mkForce "${config.programs.ssh.package}/bin/ssh-keygen";
    };
    settings = {
      feature.manyFiles = true;
      url."git@github.com:".insteadOf = "https://github.com/";
      gpg.ssh.allowedSignersFile = config.sops.secrets."git/allowed_signers".path;
    };
    includes = [ { path = config.sops.secrets."git/identity".path; } ];
  };

  programs.ssh = {
    settings = {
      "github.com".IdentityFile = lib.mkForce config.sops.secrets."ssh/id_ed25519".path;

      # A lingering master connection can hold off workspace autostop
      "coder.* *.coder".ControlPersist = "5m";
    };
    includes = [ "${config.home.homeDirectory}/.ssh/coder" ];
  };
}

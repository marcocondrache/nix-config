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

  nix.registry.nixpkgs.flake = inputs.nixpkgs;
  manual.manpages.enable = false;
  programs.home-manager.enable = true;

  programs.mise = {
    package = pkgs.mise;
    globalConfig.settings.all_compile = false;
  };

  sops = {
    age.keyFile = "${config.xdg.configHome}/sops/age/keys.txt";
    defaultSopsFile = ./secrets.yaml;
    defaultSymlinkPath = "${config.home.homeDirectory}/.secrets";
    secrets = {
      "ssh/id_ed25519" = { };
      "git/identity" = { };
      "git/allowed_signers" = { };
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

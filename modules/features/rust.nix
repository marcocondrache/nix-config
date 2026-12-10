{
  flake.modules.homeManager.rust =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      cargoHome = config.home.sessionVariables.CARGO_HOME or "${config.home.homeDirectory}/.cargo";

      # A linker wrapper rather than rustflags, which would replace a project's build.rustflags
      linker = pkgs.writeShellScript "cc-mold" ''
        exec ${lib.getExe' pkgs.gcc "cc"} -fuse-ld=mold -B${pkgs.mold}/bin "$@"
      '';
    in
    {
      home.file."${cargoHome}/config.toml".source = (pkgs.formats.toml { }).generate "cargo-config.toml" {
        build.rustc-wrapper = lib.getExe pkgs.sccache;
        target.${pkgs.stdenv.hostPlatform.rust.rustcTarget}.linker = "${linker}";
        profile.dev.split-debuginfo = "unpacked";
      };
    };
}

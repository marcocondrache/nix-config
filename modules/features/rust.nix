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

      # The default server is 127.0.0.1:4226, which every user on the host would share
      sccache = pkgs.writeShellScriptBin "sccache" ''
        export SCCACHE_SERVER_UDS="''${SCCACHE_SERVER_UDS:-''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/sccache.sock}"
        exec ${lib.getExe pkgs.sccache} "$@"
      '';
    in
    {
      home.packages = [ sccache ];

      home.file."${cargoHome}/config.toml".source = (pkgs.formats.toml { }).generate "cargo-config.toml" {
        build.rustc-wrapper = lib.getExe sccache;
        target.${pkgs.stdenv.hostPlatform.rust.rustcTarget}.linker = "${linker}";
        profile.dev.split-debuginfo = "unpacked";
      };
    };
}

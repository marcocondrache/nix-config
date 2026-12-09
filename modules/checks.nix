{ lib, self, ... }:
{
  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    let
      hosts = lib.filterAttrs (_: host: host.config.nixpkgs.hostPlatform.system == system) (
        self.nixosConfigurations // self.darwinConfigurations
      );

      lint =
        name: tool: script:
        pkgs.runCommand name { nativeBuildInputs = [ tool ]; } ''
          cp -r ${self} source
          chmod -R u+w source
          cd source
          ${script}
          touch $out
        '';
    in
    {
      checks = lib.mapAttrs (_: host: host.config.system.build.toplevel) hosts // {
        # The sandbox has no .git to mark the tree root
        formatting = lint "formatting" config.formatter "treefmt --ci --tree-root . --walk filesystem";
        statix = lint "statix" pkgs.statix "statix check";
        deadnix = lint "deadnix" pkgs.deadnix "deadnix --fail";
      };
    };
}

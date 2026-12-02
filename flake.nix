{
  description = "Advent of Code 2026 solutions in Lean 4";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      forEachSupportedSystem =
        f:
        lib.genAttrs [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (
          system: f system nixpkgs.legacyPackages.${system}
        );

      days = lib.mapAttrs' (dir: _: lib.nameValuePair (lib.toLower dir) ./${dir}) (
        lib.filterAttrs (dir: type: type == "directory" && builtins.match "Day[0-9]{2}" dir != null) (
          builtins.readDir ./.
        )
      );

      dayPackages = forEachSupportedSystem (
        _: pkgs: lib.mapAttrs (name: dir: pkgs.callPackage ./day.nix { inherit name dir; }) days
      );
    in
    {
      packages = dayPackages;

      devShells = forEachSupportedSystem (
        system: pkgs:
        let
          days = lib.attrValues dayPackages.${system};
          allLeanDeps = lib.unique (lib.concatMap (day: day.passthru.allLeanDeps) days);
          # Lake ignores LEAN_PATH. These overrides, plus each day's empty manifest, stop it cloning.
          overrides = pkgs.writeText "lake-overrides.json" (
            builtins.toJSON {
              schemaVersion = "1.2.0";
              packages = map (dep: {
                type = "path";
                name = dep.passthru.lakePackageName;
                inherited = false;
                dir = "${dep}";
              }) allLeanDeps;
            }
          );
          lakeWrapper = pkgs.runCommand "lake-wrapper" { nativeBuildInputs = [ pkgs.makeBinaryWrapper ]; } ''
            makeBinaryWrapper ${pkgs.leanPackages.lean4}/bin/lake $out/bin/lake --add-flags --packages=${overrides}
          '';
        in
        {
          default = pkgs.mkShell {
            inputsFrom = days;
            packages = [
              lakeWrapper
              pkgs.aoc-cli
            ];
          };
        }
      );

      formatter = forEachSupportedSystem (_: pkgs: pkgs.nixfmt-tree);
    };
}

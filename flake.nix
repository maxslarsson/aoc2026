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
          system: f nixpkgs.legacyPackages.${system}
        );

      days = lib.pipe ./. [
        builtins.readDir
        (lib.filterAttrs (dir: type: type == "directory" && builtins.match "Day[0-9]{2}" dir != null))
        (lib.mapAttrs' (dir: _: lib.nameValuePair (lib.toLower dir) ./${dir}))
      ];

      dayPackages = forEachSupportedSystem (
        pkgs: lib.mapAttrs (name: dir: pkgs.callPackage ./nix/day.nix { inherit name dir; }) days
      );
    in
    {
      packages = dayPackages;

      devShells = forEachSupportedSystem (
        pkgs:
        let
          days = lib.attrValues dayPackages.${pkgs.stdenv.hostPlatform.system};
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
        in
        {
          default = pkgs.mkShell {
            inputsFrom = days;
            packages = [ pkgs.aoc-cli ];
            shellHook = ''
              root=$(git rev-parse --show-toplevel)
              for day in ${toString (map (day: baseNameOf day.src) days)}; do
                [ -d "$root/$day" ] || continue
                mkdir -p "$root/$day/.lake"
                ln -sfn ${overrides} "$root/$day/.lake/package-overrides.json"
              done
            '';
          };
        }
      );

      apps = forEachSupportedSystem (pkgs: {
        download = {
          type = "app";
          program = lib.getExe (pkgs.callPackage ./nix/download.nix { });
          meta.description = "Download a day's puzzle input and text into inputs/ with aoc-cli";
        };
      });

      formatter = forEachSupportedSystem (pkgs: pkgs.callPackage ./nix/treefmt.nix { });
    };
}

{
  treefmt,
  nixfmt,
  leanPackages,
  fetchFromGitHub,
}:
let
  # Lean has no official formatter. leanfmt parses with Lean's own parser and leaves a file alone if its safety checks fail.
  leanfmt = leanPackages.buildLakePackage (finalAttrs: {
    pname = "leanfmt";
    version = "1.0.0";
    src = fetchFromGitHub {
      owner = "duckki";
      repo = "leanfmt";
      tag = "v${finalAttrs.version}";
      hash = "sha256-VZfCwu1BSAFSACrSsvGDzIxnlgSzqNeZMO15qc/t/u4=";
    };
    # fmt links libleanshared through @rpath, and the macOS linker wrapper adds no rpath.
    env.NIX_LDFLAGS = "-rpath ${leanPackages.lean4}/lib/lean";
    isLibrary = false;
    buildTargets = [ "fmt" ];
    meta.mainProgram = "fmt";
  });
in
treefmt.withConfig {
  # leanfmt runs `lake env` in each day's folder and finds the sysroot through `lean`.
  runtimeInputs = [
    nixfmt
    leanfmt
    leanPackages.lean4
  ];
  settings = {
    on-unmatched = "info";
    formatter.nixfmt = {
      command = "nixfmt";
      includes = [ "*.nix" ];
    };
    formatter.lean = {
      command = "fmt";
      includes = [ "*.lean" ];
    };
  };
}

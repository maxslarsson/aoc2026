{
  leanPackages,
  name,
  dir,
}:
let
  lakefile = builtins.fromTOML (builtins.readFile (dir + "/lakefile.toml"));
in
leanPackages.buildLakePackage {
  pname = name;
  version = "0";
  src = dir;
  isLibrary = false;
  leanDeps = map (req: leanPackages.${req.name}) (lakefile.require or [ ]);
  meta.mainProgram = (builtins.head lakefile.lean_exe).name;
}

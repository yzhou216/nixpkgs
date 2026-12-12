{
  lib,
  mkKdeDerivation,
  python3,
  php,
  qttools,
  graphviz,
}:
mkKdeDerivation {
  pname = "kcachegrind";

  extraNativeBuildInputs = [ qttools ];
  extraBuildInputs = [
    python3 # Shebang of bin/hotshot2calltree
    php # Shebang of bin/pprof2calltree
  ];

  qtWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [ graphviz ])
  ];
}

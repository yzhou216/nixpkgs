{
  wrapCC,
  gcc,
  overrideCC,
  stdenv,
  buildPackages,
}:
let
  # Use the same GCC version as the one from stdenv by default
  gdc = gcc.cc.override {
    name = "gdc";
    langD = true;
    langCC = false;
    langC = false;
    profiledCompiler = false;
    # The D front end has been written in D since GCC 12
    stdenv = overrideCC stdenv buildPackages.gdc-bootstrap;
  };
in
wrapCC (
  gdc.overrideAttrs {
    # The compiler for the build platform comes first on PATH, so in a native
    # build it also compiles the C++ sources of GCC.  These must be compiled
    # with the C++ compiler of the bootstrap GDC, which links them.
    depsBuildBuild = [ buildPackages.gdc-bootstrap ];
  }
)

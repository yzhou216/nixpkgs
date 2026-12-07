{
  wrapCC,
  gcc,
  overrideCC,
  stdenv,
  buildPackages,
}:
# Use the same GCC version as the one from stdenv by default
wrapCC (
  gcc.cc.override {
    name = "gdc";
    langD = true;
    langCC = false;
    langC = false;
    profiledCompiler = false;
    # The D front end has been written in D since GCC 12
    stdenv = overrideCC stdenv buildPackages.gdc-bootstrap;
  }
)

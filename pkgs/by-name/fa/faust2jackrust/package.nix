{
  bashNonInteractive,
  faust,
  libjack2,
  cargo,
  binutils,
  gcc,
  gnumake,
  openssl,
  pkg-config,

}:

faust.wrapWithBuildEnv {

  baseName = "faust2jackrust";

  strictDeps = true;

  buildInputs = [
    bashNonInteractive # Shebang of faust2jackrust
  ];

  propagatedBuildInputs = [
    libjack2
    cargo
    binutils
    gcc
    gnumake
    openssl
    pkg-config
  ];
}

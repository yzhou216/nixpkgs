{
  lib,
  stdenv,
  fetchurl,
  autoconf,
  libtool,
  bison,
  flex,
  automake,
  udevCheckHook,
  bashNonInteractive,
}:

stdenv.mkDerivation (
  import ./common.nix {
    inherit fetchurl lib;
    pname = "linux-gpib-user";
  }
  // {

    strictDeps = true;

    nativeBuildInputs = [
      autoconf
      libtool
      bison
      flex
      automake
      udevCheckHook
    ];

    buildInputs = [
      bashNonInteractive # Shebangs of the udev helper scripts
    ];

    configureFlags = [
      "--sysconfdir=$(out)/etc"
      "--prefix=$(out)"
    ];

    doInstallCheck = true;
  }
)

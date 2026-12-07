{
  lib,
  stdenv,
  fetchurl,
  gmp,
  mpfr,
  libmpc,
  zlib,
}:

# GCC 11 is the last release whose D front end is written in C++, so it builds
# from a C++ compiler alone.  Its GDC only serves to build the D front end of a
# current GCC, which is written in D.  C++ is enabled as well, so that this
# compiler is a complete toolchain with its own libstdc++.
stdenv.mkDerivation (finalAttrs: {
  pname = "gdc-bootstrap";
  version = "11.5.0";

  src = fetchurl {
    url = "mirror://gcc/releases/gcc-${finalAttrs.version}/gcc-${finalAttrs.version}.tar.xz";
    hash = "sha256-puIYaOrVRc+H8MAfhCduS1KB1nIJhZHByJYkHwk2NHg=";
  };

  buildInputs = [
    gmp
    mpfr
    libmpc
    zlib
  ];

  # GCC does not support building in its source directory
  preConfigure = ''
    mkdir ../build
    cd ../build
    configureScript=../$sourceRoot/configure
  '';

  configureFlags = [
    "--enable-languages=c,c++,d"
    "--disable-bootstrap"
    "--disable-multilib"
    "--disable-nls"
    "--disable-libsanitizer"
    "--with-system-zlib"
    "--with-native-system-header-dir=${lib.getDev stdenv.cc.libc}/include"
  ];

  # The new compiler links the target libraries without a wrapper; this lets
  # it find the start files of the C library.
  env.LIBRARY_PATH = "${lib.getLib stdenv.cc.libc}/lib";

  hardeningDisable = [ "format" ];

  enableParallelBuilding = true;

  passthru = {
    isGNU = true;
    langC = true;
    langCC = true;
    langD = true;
    hardeningUnsupportedFlags = [
      # These add options of the C family, which GDC does not take
      "fortify"
      "format"
      "glibcxxassertions"
      "libcxxhardeningextensive"
      "libcxxhardeningfast"
      # Added in GCC 12 and 13
      "strictflexarrays1"
      "strictflexarrays3"
      "trivialautovarinit"
    ];
  };

  meta = {
    description = "GNU D compiler from GCC 11, used to bootstrap GDC";
    homepage = "https://gcc.gnu.org/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ yiyu ];
    platforms = lib.platforms.linux;
  };
})

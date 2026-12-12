{
  lib,
  stdenv,
  fetchurl,
  libtool,
  cmake,
  libxml2,
  cppunit,
  boost,
  apr,
  aprutil,
  db,
  expat,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "log4cxx";
  version = "1.7.0";

  src = fetchurl {
    url = "mirror://apache/logging/log4cxx/${finalAttrs.version}/apache-log4cxx-${finalAttrs.version}.tar.gz";
    hash = "sha256-uUP/FwOT5M44GrTEkUOWEnv01E+4vR8OXvhFPzxNNkw=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt --replace "\\\''${prefix}/" ""
  '';

  buildInputs = [
    libxml2
    cppunit
    boost
    apr
    aprutil
    db
    expat
  ];
  strictDeps = true;
  nativeBuildInputs = [
    libtool
    cmake
  ];

  # FindAPR and FindAPR-Util otherwise look up these scripts in PATH
  cmakeFlags = [
    "-DAPR_CONFIG_EXECUTABLE=${lib.getDev apr}/bin/apr-1-config"
    "-DAPR_UTIL_CONFIG_EXECUTABLE=${lib.getDev aprutil}/bin/apu-1-config"
  ];

  meta = {
    homepage = "https://logging.apache.org/log4cxx/index.html";
    description = "Logging framework for C++ patterned after Apache log4j";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})

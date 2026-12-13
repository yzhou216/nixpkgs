{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "log4cpp";
  version = "1.1.4";

  src = fetchurl {
    url = "mirror://sourceforge/log4cpp/log4cpp-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-aWETZZ5CZUBiUnSoslEFLMBDBtjuXEKgx2OfOcqQydY=";
  };

  strictDeps = true;

  enableParallelBuilding = true;

  # log4cpp-config runs on the build platform
  postFixup = ''
    patchShebangs --build $out/bin/log4cpp-config
  '';

  meta = {
    homepage = "https://log4cpp.sourceforge.net/";
    description = "Logging framework for C++ patterned after Apache log4j";
    mainProgram = "log4cpp-config";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
  };
})

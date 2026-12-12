{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libcdaudio";
  version = "0.99.12p2";

  src = fetchurl {
    url = "mirror://sourceforge/libcdaudio/libcdaudio-${finalAttrs.version}.tar.gz";
    sha256 = "1fsy6dlzxrx177qc877qhajm9l4g28mvh06h2l15rxy4bapzknjz";
  };

  strictDeps = true;

  # libcdaudio-config runs on the build platform
  postFixup = ''
    patchShebangs --build $out/bin/libcdaudio-config
  '';

  meta = {
    description = "Portable library for controlling audio CDs";
    mainProgram = "libcdaudio-config";
    homepage = "https://libcdaudio.sourceforge.net";
    platforms = lib.platforms.linux;
    license = lib.licenses.lgpl2;
  };
})

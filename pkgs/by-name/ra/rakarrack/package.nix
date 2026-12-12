{
  lib,
  stdenv,
  fetchurl,
  alsa-lib-with-plugins,
  alsa-utils,
  fltk_1_3,
  libjack2,
  libxft,
  libxpm,
  libjpeg,
  libpng,
  libsamplerate,
  libsndfile,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rakarrack";
  version = "0.6.1";

  src = fetchurl {
    url = "mirror://sourceforge/rakarrack/rakarrack-${finalAttrs.version}.tar.bz2";
    sha256 = "1rpf63pdn54c4yg13k7cb1w1c7zsvl97c4qxcpz41c8l91xd55kn";
  };

  hardeningDisable = [ "format" ];

  patches = [
    ./fltk-path.patch
    # https://sourceforge.net/p/rakarrack/git/merge-requests/2/
    ./looper-preset.patch
  ];

  configureFlags = [
    "FLTKCONFIG=${lib.getExe' (lib.getDev fltk_1_3) "fltk-config"}"
    # Only checked for by configure, called by name at run time
    "ACONNECT=${lib.getExe' alsa-utils "aconnect"}"
  ];

  strictDeps = true;

  buildInputs = [
    alsa-lib-with-plugins
    alsa-utils
    fltk_1_3
    libjack2
    libxft
    libxpm
    libjpeg
    libpng
    libsamplerate
    libsndfile
    zlib
  ];

  meta = {
    description = "Multi-effects processor emulating a guitar effects pedalboard";
    homepage = "https://rakarrack.sourceforge.net";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };
})

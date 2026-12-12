{
  lib,
  stdenv,
  fetchFromGitHub,
  which,
  libpulseaudio,
  fftwSinglePrec,
  lame,
  zlib,
  libGLU,
  libGL,
  alsa-lib,
  freetype,
  perl,
  python3,
  pkg-config,
  libsamplerate,
  libbluray,
  lzo,
  libx11,
  libxv,
  libxrandr,
  libxvmc,
  libxinerama,
  libxxf86vm,
  libxmu,
  yasm,
  libuuid,
  taglib,
  libtool,
  autoconf,
  automake,
  file,
  libsForQt5,
  exiv2,
  linuxHeaders,
  soundtouch,
  libzip,
  libhdhomerun,
}:

stdenv.mkDerivation rec {
  pname = "mythtv";
  version = "35.0";

  src = fetchFromGitHub {
    owner = "MythTV";
    repo = "mythtv";
    tag = "v${version}";
    hash = "sha256-4mWtPJi2CBoek8LWEfdFxe1ybomAOCTWBTKExMm7nLU=";
  };

  patches = [
    # Disable sourcing /etc/os-release
    ./dont-source-os-release.patch
  ];

  setSourceRoot = "sourceRoot=$(echo */mythtv)";

  buildInputs = [
    freetype
    libsForQt5.qtbase
    libsForQt5.qtscript
    # Wayland QPA plugin: wrapQtAppsHook does not pick it up from qtbase
    # propagation under strictDeps
    libsForQt5.qtwayland
    lame
    zlib
    libGLU
    libGL
    perl
    python3 # Shebangs of share/mythtv/metadata/Music/mbutils.py
    libsamplerate
    libbluray
    lzo
    alsa-lib
    libpulseaudio
    fftwSinglePrec
    libx11
    libxv
    libxrandr
    libxvmc
    libxmu
    libxinerama
    libxxf86vm
    libxmu
    libuuid
    taglib
    exiv2
    soundtouch
    libzip
    libhdhomerun
  ];

  strictDeps = true;

  nativeBuildInputs = [
    perl # pod2man
    pkg-config
    which
    yasm
    libtool
    autoconf
    automake
    file
    # qmakePathHook only reads native inputs, so the script module's mkspecs
    # (qt_lib_script.pri) must be here for "QT += script" in the .pro files
    libsForQt5.qtscript
    libsForQt5.wrapQtAppsHook
  ];

  configureFlags = [ "--dvb-path=${linuxHeaders}/include" ];

  enableParallelBuilding = true;

  meta = {
    homepage = "https://www.mythtv.org/";
    description = "Open Source DVR";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };
}

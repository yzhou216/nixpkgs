{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  libtool,
  gettext,
  libpng,
  libjpeg,
  libxinerama,
  freetype,
  SDL,
  libGL,
  libmysqlclient,
  fontconfig,
  perl,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "libagar";
  version = "1.7.1";

  src = fetchurl {
    url = "https://stable.hypertriton.com/agar/agar-${finalAttrs.version}.tar.gz";
    hash = "sha256-0euZTIJizXDfHU2UYsVFMInbXcgV0BtXZ1CMKSOlllw=";
  };

  preConfigure = ''
    substituteInPlace configure \
      --replace-fail '_BSD_SOURCE' '_DEFAULT_SOURCE'
  '';

  configureFlags = [
    "--enable-nls=no"
    "--with-jpeg=${libjpeg.dev}"
    "--with-png=${lib.getDev libpng}"
    "--with-sdl=${lib.getDev SDL}"
    "--with-gl=${libGL}"
    "--with-mysql=${libmysqlclient}"
  ];

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    libtool
    gettext
    perl
  ];

  buildInputs = [
    libxinerama
    SDL
    libGL
    libmysqlclient
    freetype
    libpng
    libjpeg
    fontconfig
  ];

  # agar-config and the other *-config scripts run on the build platform
  postFixup = ''
    patchShebangs --build $out/bin/*-config
  '';

  meta = {
    description = "Cross-platform GUI toolkit";
    homepage = "http://libagar.org/index.html";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ ramkromberg ];
    platforms = lib.platforms.linux;
  };
})

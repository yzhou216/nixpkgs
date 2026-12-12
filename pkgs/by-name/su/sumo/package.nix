{
  lib,
  bashNonInteractive,
  bzip2,
  cmake,
  eigen,
  fetchFromGitHub,
  ffmpeg,
  fox_1_6,
  gdal,
  git,
  gl2ps,
  gpp,
  gtest,
  jdk,
  libGL,
  libGLU,
  libx11,
  libjpeg,
  libpng,
  libtiff,
  libxcrypt,
  openscenegraph,
  proj,
  python3,
  python3Packages,
  stdenv,
  swig,
  xercesc,
  libxrender,
  libxrandr,
  libxft,
  libxfixes,
  libxext,
  libxcursor,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sumo";
  version = "1.28.0";

  src = fetchFromGitHub {
    owner = "eclipse-sumo";
    repo = "sumo";
    tag = "v${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-nAQpHe6N0Wl8XeYMqvTJV8f2m9Fjq6s7HxLgYmt57ns=";
    fetchSubmodules = true;
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    git
    jdk # javac
    python3 # CMake needs the interpreter
    swig
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of scripts in share/sumo/tools
    bzip2
    eigen
    ffmpeg
    fox_1_6
    gdal
    gl2ps
    gpp
    gtest
    jdk
    libGL
    libGLU
    libjpeg
    libpng
    libtiff
    libxcrypt
    openscenegraph
    proj
    python3Packages.setuptools
    xercesc
    zlib
    python3
    libx11
    libxcursor
    libxext
    libxfixes
    libxft
    libxrandr
    libxrender
  ];

  cmakeFlags = [
    # FindFOX looks up fox-config in PATH; without it the GUI is not built
    (lib.cmakeFeature "FOX_CONFIG" (lib.getExe' (lib.getDev fox_1_6) "fox-config"))
  ];

  meta = {
    description = "SUMO traffic simulator";
    longDescription = ''
      Eclipse SUMO is an open source, highly
      portable, microscopic and continuous traffic simulation package
      designed to handle large networks. It allows for intermodal
      simulation including pedestrians and comes with a large set of
      tools for scenario creation.
    '';
    homepage = "https://github.com/eclipse/sumo";
    license = lib.licenses.epl20;
    maintainers = [ ];
    teams = [ lib.teams.geospatial ];
  };
})

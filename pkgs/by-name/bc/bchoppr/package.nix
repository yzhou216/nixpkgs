{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  cairo,
  libx11,
  lv2,
  libsndfile,
  cpio,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bchoppr";
  version = "1.12.8";

  src = fetchFromGitHub {
    owner = "sjaehn";
    repo = "bchoppr";
    tag = finalAttrs.version;
    hash = "sha256-zbRriQ5pcoQ1Hi1gux2kM260kGxFzng251og/niUiLQ=";
    fetchSubmodules = true;
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    cpio
  ];
  buildInputs = [
    cairo
    libx11
    lv2
    libsndfile
  ];

  installFlags = [ "PREFIX=$(out)" ];

  enableParallelBuilding = true;

  meta = {
    homepage = "https://github.com/sjaehn/BChoppr";
    description = "Audio stream chopping LV2 plugin";
    maintainers = [ lib.maintainers.magnetophon ];
    platforms = lib.platforms.linux;
    license = lib.licenses.gpl3Plus;
  };
})

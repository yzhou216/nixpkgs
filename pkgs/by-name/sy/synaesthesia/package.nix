{
  stdenv,
  lib,
  fetchzip,
  SDL,
  pkg-config,
  libsm,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "synaesthesia";
  version = "2.4";

  src = fetchzip {
    url = "https://logarithmic.net/pfh-files/synaesthesia/synaesthesia-${finalAttrs.version}.tar.gz";
    sha256 = "0nzsdxbah0shm2vlziaaw3ilzlizd3d35rridkpg40nfxmq84qnx";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    SDL
    libsm
  ];

  configureFlags = [
    # AM_PATH_SDL looks for sdl-config in PATH
    "--with-sdl-prefix=${lib.getDev SDL}"
  ];

  meta = {
    homepage = "https://logarithmic.net/pfh/synaesthesia";
    description = "Program for representing sounds visually";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    maintainers = [ ];
    mainProgram = "synaesthesia";
  };
})

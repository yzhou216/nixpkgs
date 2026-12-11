{
  lib,
  stdenv,
  fetchgit,
  pkg-config,
  autoreconfHook,
  glib,
  python3,
  check,
  libxcrypt,
}:

stdenv.mkDerivation {
  pname = "libsigrokdecode";
  version = "0.5.3-unstable-2024-10-01";

  src = fetchgit {
    url = "git://sigrok.org/libsigrokdecode";
    rev = "71f451443029322d57376214c330b518efd84f88";
    hash = "sha256-aW0llB/rziJxLW3OZU1VhxeM3MDWsaMVVgvDKZzdiIY=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
    python3 # tools/install-decoders
  ];
  buildInputs = [
    glib
    python3
    libxcrypt
  ];
  checkInputs = [ check ];
  doCheck = true;

  meta = {
    description = "Protocol decoding library for the sigrok signal analysis software suite";
    homepage = "https://sigrok.org/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      bjornfor
      vifino
    ];
  };
}

{
  lib,
  stdenv,
  fetchFromCodeberg,
  autoconf-archive,
  autoreconfHook,
  pkg-config,
  libstrophe,
  glib,
  gpgme,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xmppc";
  version = "0.1.2";

  src = fetchFromCodeberg {
    owner = "Anoxinon_e.V.";
    repo = "xmppc";
    rev = finalAttrs.version;
    hash = "sha256-qE54dhIw+vrZbd4LV/ThNJiRysJtqB3bU8zv84gcnh0=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoconf-archive
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libstrophe
    glib
    gpgme
  ];

  configureFlags = [
    "ac_cv_path_GPGME_CONFIG=${lib.getExe' (lib.getDev gpgme) "gpgme-config"}"
  ];

  preAutoreconf = ''
    mkdir m4
  '';

  meta = {
    description = "Command Line Interface Tool for XMPP";
    mainProgram = "xmppc";
    homepage = "https://codeberg.org/Anoxinon_e.V./xmppc";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.jugendhacker ];
  };
})

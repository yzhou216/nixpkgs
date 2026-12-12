{
  lib,
  stdenv,
  fetchgit,
  autoreconfHook,
  bashNonInteractive,
  pkg-config,
  curl,
  gnunet,
  jansson,
  libgcrypt,
  libmicrohttpd,
  libnfc,
  libsodium,
  qrencode,
  taler-exchange,
  taler-merchant,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "taler-mdb";
  version = "1.3.0";

  src = fetchgit {
    url = "https://git-www.taler.net/taler-mdb.git";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-bslsC/m75kt8JoIQPp53u64SxghwZloOHehctphpNwI=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    curl # libcurl.m4
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of installed scripts
    curl
    gnunet
    jansson
    libgcrypt
    libmicrohttpd
    libnfc
    libsodium
    qrencode
    taler-exchange
    taler-merchant
  ];

  configureFlags = [ "--with-libcurl=${lib.getDev curl}" ];

  doCheck = true;

  meta = {
    homepage = "https://git-www.taler.net/taler-mdb.git";
    description = "Sales integration with the Multi-Drop-Bus of Snack machines, NFC readers and QR code display";
    license = lib.licenses.agpl3Plus;
    teams = with lib.teams; [ ngi ];
    maintainers = [ ];
    mainProgram = "taler-mdb";
  };
})

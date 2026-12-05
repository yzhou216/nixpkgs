{
  lib,
  stdenv,
  autoreconfHook,
  pkg-config,
  fetchurl,
  expat,
  gpgme,
  libgcrypt,
  libxml2,
  libxslt,
  gnutls,
  curl,
  docbook_xsl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libdatovka";
  version = "0.7.2";

  src = fetchurl {
    url = "https://gitlab.nic.cz/datovka/libdatovka/-/archive/v${finalAttrs.version}/libdatovka-v${finalAttrs.version}.tar.gz";
    sha256 = "sha256-pct+COy7ibyNtwB8l/vDnEHBUEihlo5OaoXWXVRJBrQ=";
  };

  patches = [
    ./libdatovka-deprecated-fn-curl.patch
  ];

  configureFlags = [
    "--with-docbook-xsl-stylesheets=${docbook_xsl}/xml/xsl/docbook"
    "--with-gpgme-prefix=${lib.getDev gpgme}"
    "--with-libcurl=${lib.getDev curl}"
    "--with-libgcrypt-prefix=${lib.getDev libgcrypt}"
    "XML2_CONFIG=${lib.getExe' (lib.getDev libxml2) "xml2-config"}"
  ];

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
    libxslt # xsltproc
  ];
  buildInputs = [
    expat
    gpgme
    libgcrypt
    libxml2
    gnutls
    curl
    docbook_xsl
  ];

  meta = {
    description = "Client library for accessing SOAP services of Czech government-provided Databox information system";
    homepage = "https://gitlab.nic.cz/datovka/libdatovka";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.ovlach ];
    platforms = lib.platforms.linux;
  };
})

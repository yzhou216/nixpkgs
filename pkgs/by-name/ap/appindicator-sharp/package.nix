{
  autoreconfHook,
  fetchFromGitHub,
  lib,
  libappindicator,
  mono,
  gtk-sharp-3_0,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "appindicator-sharp";
  version = "0-unstable-2016-01-18";

  src = fetchFromGitHub {
    owner = "sundermann";
    repo = "appindicator-sharp";
    rev = "5a79cde93da6d68a4b1373f1ce5796c3c5fe1b37";
    sha256 = "sha256:1i0vqbp05l29f5v9ygp7flm4s05pcnn5ivl578mxmhb51s7ncw6l";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    gtk-sharp-3_0 # gapi3-parser, gapi3-fixup and gapi3-codegen
    mono
    pkg-config
  ];

  buildInputs = [
    gtk-sharp-3_0
    libappindicator
    mono # mono.pc
  ];

  configureFlags = [ "ac_cv_path_MDOC=no" ];
  installFlags = [ "GAPIXMLDIR=/tmp/gapixml" ];

  meta = {
    description = "Bindings for appindicator using gobject-introspection";
    homepage = "https://github.com/sundermann/appindicator-sharp";
    license = lib.licenses.lgpl3Only;
    maintainers = with lib.maintainers; [ kevincox ];
  };
}

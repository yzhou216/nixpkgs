{
  lib,
  mkDerivation,
  fetchurl,
  cmake,
  pkg-config,
  polkit,
  glib,
  qtbase,
}:

mkDerivation rec {
  pname = "polkit-qt-1";
  version = "0.114.0";

  src = fetchurl {
    url = "mirror://kde/stable/polkit-qt-1/polkit-qt-1-${version}.tar.xz";
    hash = "sha256-LrDyJEWIgpX/or+8DDaThHoPlzu2sMPkzOAhi+fjkH4=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    glib
    polkit
    qtbase
  ];

  meta = {
    description = "Qt wrapper around PolKit";
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
}

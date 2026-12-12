{
  lib,
  stdenv,
  fetchurl,
  tcl,
  tk,
  libx11,
  makeWrapper,
  bashNonInteractive,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "chessdb";
  version = "3.6.19-beta-1";

  src = fetchurl {
    url = "mirror://sourceforge/chessdb/ChessDB-${finalAttrs.version}.tar.gz";
    sha256 = "0brc3wln3bxp979iqj2w1zxpfd0pch8zzazhdmwf7acww4hrsz62";
  };

  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    tcl # tclsh runs configure
  ];
  buildInputs = [
    tcl
    tk
    libx11
    bashNonInteractive # Shebangs of chessdb and the sc_* scripts
  ];

  makeFlags = [
    "BINDIR=$(out)/bin"
    "SHAREDIR=$(out)/share/chessdb"
    "SOUNDSDIR=$(out)/share/chessdb/sounds"
    "TBDIR=$(out)/share/chessdb/tablebases"
    "MANDIR=$(out)/man"
  ];

  meta = {
    homepage = "https://chessdb.sourceforge.net/";
    description = "Free chess database";
    platforms = lib.platforms.linux;
    license = lib.licenses.gpl2Only;
  };
})

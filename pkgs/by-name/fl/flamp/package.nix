{
  lib,
  stdenv,
  fetchgit,
  autoreconfHook,
  pkg-config,
  fltk_1_3,
  gettext,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "flamp";
  version = "2.2.14";

  src = fetchgit {
    url = "https://git.code.sf.net/p/fldigi/flamp";
    rev = "v${finalAttrs.version}";
    hash = "sha256-y8x/0rLJSHL1B61ODtjmf2S6W7ChZasBfFE9lc66FSI=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    gettext
  ];

  buildInputs = [
    fltk_1_3
  ];

  configureFlags = [ "FLTK_CONFIG=${lib.getExe' (lib.getDev fltk_1_3) "fltk-config"}" ];

  enableParallelBuilding = true;

  meta = {
    description = "Digital modem program";
    homepage = "https://sourceforge.net/projects/fldigi/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ stteague ];
    platforms = lib.platforms.unix;
    mainProgram = "flamp";
  };
})

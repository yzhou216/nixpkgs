{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  wxwidgets_3_2,
  boost,
  firebird,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.9.14";
  pname = "flamerobin";

  src = fetchFromGitHub {
    owner = "mariuz";
    repo = "flamerobin";
    tag = finalAttrs.version;
    hash = "sha256-IwJEFF3vP0BC9PoMoY+XPLT+ygXnFXP/TWaqjdQWs8s=";
  };

  enableParallelBuilding = true;

  strictDeps = true;
  nativeBuildInputs = [ cmake ];

  buildInputs = [
    wxwidgets_3_2
    boost
    firebird
  ];

  cmakeFlags = [
    "-DwxWidgets_CONFIG_EXECUTABLE=${lib.getExe' (lib.getDev wxwidgets_3_2) "wx-config"}"
  ];

  meta = {
    description = "Database administration tool for Firebird RDBMS";
    homepage = "https://github.com/mariuz/flamerobin";
    license = lib.licenses.AND [
      lib.licenses.mit
      (lib.licenses.mkLicense {
        shortName = "ibpp";
        fullName = "IBPP License v1.1";
        url = "https://ibpp.sourceforge.io/license";
      })
      lib.licenses.lgpl2Only
    ];
    maintainers = with lib.maintainers; [ uralbash ];
    platforms = lib.platforms.unix;
    mainProgram = "flamerobin";
  };
})

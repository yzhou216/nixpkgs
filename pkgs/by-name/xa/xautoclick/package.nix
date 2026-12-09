{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  libxtst,
  pkg-config,
  cmake,
  libevdev,
  gtkSupport ? true,
  gtk3,
  glib,
  wrapGAppsHook3,
  fltkSupport ? true,
  fltk,
  qtSupport ? true,
  qt5,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xautoclick";
  version = "0.34";

  src = fetchFromGitHub {
    owner = "qarkai";
    repo = "xautoclick";
    rev = "v${finalAttrs.version}";
    sha256 = "GN3zI5LQnVmRC0KWffzUTHKrxcqnstiL55hopwTTwpE=";
  };

  patches = [
    (fetchpatch {
      name = "bump-cmake-required-version.patch";
      url = "https://github.com/qarkai/xautoclick/commit/a6cd4058fa7d8579bf4ada3f48441f333fca9dab.patch?full_index=1";
      hash = "sha256-4ovcaVrXQqFZX85SnewtfjZpipcGTw52ZrTkT6iWZQM=";
    })
  ];

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ]
  ++ lib.optionals gtkSupport [ wrapGAppsHook3 ]
  ++ lib.optionals qtSupport [ qt5.wrapQtAppsHook ];
  buildInputs = [
    libevdev
    libxtst
  ]
  ++ lib.optionals gtkSupport [
    gtk3
    glib
  ]
  ++ lib.optionals fltkSupport [ fltk ]
  ++ lib.optionals qtSupport [ qt5.qtbase ];

  cmakeFlags = lib.optionals fltkSupport [
    (lib.cmakeBool "FLTK_SKIP_FLUID" true)
    (lib.cmakeFeature "FLTK_CONFIG_SCRIPT" (lib.getExe' fltk "fltk-config"))
  ];

  meta = {
    description = "Autoclicker application, which enables you to automatically click the left mousebutton";
    homepage = "https://github.com/qarkai/xautoclick";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
  };
})

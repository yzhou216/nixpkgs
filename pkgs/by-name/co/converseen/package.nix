{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  imagemagick,
  pkg-config,
  qt5,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "converseen";
  version = "0.15.2.9";

  src = fetchFromGitHub {
    owner = "Faster3ck";
    repo = "Converseen";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i1jLobCLnLZ+URPqFZWZhXnPY1a2mUDruaQFyRl9zgw=";
  };

  strictDeps = true;

  enableParallelBuilding = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    qt5.wrapQtAppsHook
  ];

  buildInputs = [
    imagemagick
    qt5.qtbase
    qt5.qttools
  ]
  # wrapQtAppsHook only sees this native propagation without strictDeps, so
  # the Wayland QPA plugins would otherwise be missing from QT_PLUGIN_PATH
  ++ lib.optional stdenv.hostPlatform.isLinux qt5.qtwayland;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Batch image converter and resizer";
    homepage = "https://converseen.fasterland.net/";
    changelog = "https://github.com/Faster3ck/Converseen/blob/${finalAttrs.src.rev}/CHANGELOG";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ naderhaj ];
    mainProgram = "converseen";
    platforms = lib.platforms.all;
  };
})

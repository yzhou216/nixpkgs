{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  adwaita-icon-theme,
  bashNonInteractive,
  gtk3,
  hicolor-icon-theme,
  xdg-utils,
  nix-update-script,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "morewaita-icon-theme";
  version = "49";

  src = fetchFromGitHub {
    owner = "somepaulo";
    repo = "MoreWaita";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DxZ7XnIIF3EKGMPXahD+aHp6lCLRmrnywn7+qWCVflo=";
  };

  postPatch = ''
    patchShebangs install.sh
  '';

  strictDeps = true;

  nativeBuildInputs = [
    gtk3
    xdg-utils
    hicolor-icon-theme # Setup hook symlinks inherited parent icon themes
  ];

  buildInputs = [
    bashNonInteractive # Shebang of _extras/custom_folder_icons.sh
  ];

  propagatedBuildInputs = [
    adwaita-icon-theme
  ];

  installPhase = ''
    runHook preInstall

    THEMEDIR="$out/share/icons/MoreWaita" ./install.sh

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Adwaita style extra icons theme for Gnome Shell";
    homepage = "https://github.com/somepaulo/MoreWaita";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      pkosel
    ];
  };
})

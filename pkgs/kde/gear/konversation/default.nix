{
  bashNonInteractive,
  mkKdeDerivation,
  python3,
  qttools,
  qtmultimedia,
  qt5compat,
}:
mkKdeDerivation {
  pname = "konversation";

  extraBuildInputs = [
    bashNonInteractive # Shebangs of share/konversation/scripts/gauge and share/konversation/scripts/tinyurl
    python3 # Shebangs of share/konversation/scripts/bug, cmd, media, sayclip, sysinfo
    qt5compat
  ];
  extraNativeBuildInputs = [
    qtmultimedia
    qttools
  ];

  meta.mainProgram = "konversation";
}

{
  lib,
  mkKdeDerivation,
  fetchurl,
  python3,
  qtspeech,
  qttools,
  kxmlgui,
}:
mkKdeDerivation rec {
  pname = "ktextaddons";
  version = "2.3.0";

  src = fetchurl {
    url = "mirror://kde/stable/ktextaddons/ktextaddons-${version}.tar.xz";
    hash = "sha256-26YMWHLmsxl7TjQnypUumvfQcX/2UDrFLCp1Yv9ivDQ=";
  };

  extraBuildInputs = [
    python3 # Shebangs of bin/kokoro_helper.py and bin/whisper_helper.py
    qtspeech
    qttools
    kxmlgui
  ];

  meta.license = with lib.licenses; [
    bsd3
    cc0
    gpl2Plus
    lgpl2Plus
    lgpl21Plus
  ];
}

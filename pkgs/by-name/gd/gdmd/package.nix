{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  replaceVars,
  gdc,
  perl,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gdmd";
  version = "0.26.0";

  src = fetchFromGitHub {
    owner = "D-Programming-GDC";
    repo = "gdmd";
    tag = "script-${finalAttrs.version}";
    hash = "sha256-AEodD6ZO3JrapU5b+R9NIAGBEkpC75uHlld7TmFWPEU=";
  };

  patches = [
    (replaceVars ./0001-gdc-store-path.diff {
      gdc_dir = "${gdc}/bin";
    })
  ];

  buildInputs = [
    gdc
    perl
  ];

  installFlags = [
    "DESTDIR=$(out)"
    "prefix="
  ];

  preInstall = ''
    install -d $out/bin $out/share/man/man1
  '';

  meta = {
    description = "Wrapper for GDC that emulates DMD's command line";
    homepage = "https://gdcproject.org";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      jtbx
      yiyu
    ];
    mainProgram = "gdmd";
  };
})

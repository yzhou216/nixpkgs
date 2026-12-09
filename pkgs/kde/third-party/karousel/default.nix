{
  lib,
  stdenv,
  fetchFromGitHub,
  kpackage,
  kwin,
  nodejs,
  typescript_5,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "karousel";
  version = "0.17";

  src = fetchFromGitHub {
    owner = "peterfajdiga";
    repo = "karousel";
    rev = "v${finalAttrs.version}";
    hash = "sha256-qrsdVyeDD4VuGQKzUqxxGt+a4zA6jOI0cSxTSnBkkgQ=";
  };

  postPatch = ''
    patchShebangs run-ts.sh
    substituteInPlace Makefile \
      --replace-fail "build: lint test" "build: test"
  '';

  strictDeps = true;

  nativeBuildInputs = [
    kpackage
    kwin # KWin/Script package structure for kpackagetool6
    nodejs
    typescript_5
  ];
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall

    kpackagetool6 --type=KWin/Script --install=./package --packageroot=$out/share/kwin/scripts

    runHook postInstall
  '';

  meta = {
    description = "Scrollable tiling Kwin script";
    homepage = "https://github.com/peterfajdiga/karousel";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ k900 ];
    platforms = lib.platforms.all;
  };
})

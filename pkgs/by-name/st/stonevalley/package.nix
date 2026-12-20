{
  lib,
  stdenv,
  fetchgit,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "stonevalley";
  version = "0-unstable-2026-12-18";

  src = fetchgit {
    url = "https://https.git.savannah.gnu.org/git/stonevalley.git/";
    rev = "5316003eb963090b4769d5042fbdbf90c592eb10";
    hash = "sha256-BJLCd26d0+OKvhn4bokTzS+AIlMkKjn1obYD6emxRmY=";
  };

  outputs = [
    "out"
    "dev"
  ];

  buildPhase = with stdenv.hostPlatform; ''
    runHook preBuild

    mkdir build
    for source in src/*.c; do
      object="build/$(basename "''${source%.c}").o"
      $CC -O3 $NIX_CFLAGS_COMPILE -fPIC -c "$source" -o "$object"
    done

    $AR crs build/libstonevalley.a build/*.o
    $CC -O3 ${if isDarwin then "-dynamiclib" else "-shared"} \
      -o build/libstonevalley${extensions.sharedLibrary} build/*.o

    runHook postBuild
  '';

  installPhase = with stdenv.hostPlatform.extensions; ''
    runHook preInstall

    install -D --mode=644 src/*.h --target-directory="$dev/include"
    install -Dm644 build/libstonevalley.a --target-directory="$out/lib"
    install -D build/libstonevalley${sharedLibrary} \
      --target-directory="$out/lib"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Algorithm and data structure library";
    homepage = "https://savannah.nongnu.org/projects/stonevalley/";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [ yiyu ];
    platforms = lib.platforms.all;
  };
})

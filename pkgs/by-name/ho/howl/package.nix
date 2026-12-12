{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  makeWrapper,
  pkg-config,
  gtk3,
  librsvg,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "howl";
  version = "0.6";

  # Use the release tarball containing pre-downloaded dependencies sources
  src = fetchurl {
    url = "https://github.com/howl-editor/howl/releases/download/${finalAttrs.version}/howl-${finalAttrs.version}.tgz";
    sha256 = "1qc58l3rkr37cj6vhf8c7bnwbz93nscyraz7jxqwjq6k4gj0cjw3";
  };

  sourceRoot = "howl-${finalAttrs.version}/src";

  # The Makefile uses "/usr/local" if not explicitly overridden
  installFlags = [ "PREFIX=$(out)" ];

  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];
  buildInputs = [
    bashNonInteractive # Shebangs of howl-spec and down_manual.sh
    gtk3
    librsvg
  ];
  enableParallelBuilding = true;

  # Required for the program to properly load its SVG assets
  postInstall = ''
    wrapProgram $out/bin/howl \
      --set GDK_PIXBUF_MODULE_FILE "${librsvg}/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
  '';

  meta = {
    homepage = "https://howl.io/";
    description = "General purpose, fast and lightweight editor with a keyboard-centric minimalistic user interface";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ euxane ];
    mainProgram = "howl";

    # Howl builds fail for aarch64-linux
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
  };
})

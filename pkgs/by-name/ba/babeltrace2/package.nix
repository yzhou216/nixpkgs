{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  autoreconfHook,
  pkg-config,
  glib,
  elfutils,
  bison,
  flex,
  asciidoc,
  xmlto,
  docbook_xml_dtd_45,
  docbook_xsl,
  enablePython ? false,
  python ? null,
  pythonPackages ? null,
  swig,
  ensureNewerSourcesForZipFilesHook,
}:

stdenv.mkDerivation rec {
  pname = "babeltrace2";
  version = "2.1.2";

  src = fetchFromGitHub {
    owner = "efficios";
    repo = "babeltrace";
    rev = "v${version}";
    hash = "sha256-4vqeIwCWEAzsHTdM2S2grF7F4vPqiWTeTEZpxsqf2g8=";
  };

  # SWIG 4.5 no longer defines PyString_FromString and
  # SWIG_Python_str_FromChar.  The patch touches only the Python bindings, so
  # apply it only when building them.
  patches = lib.optionals enablePython [
    (fetchpatch {
      name = "babeltrace2-swig-4.5.patch";
      url = "https://github.com/efficios/babeltrace/commit/1c59884d4ddf384b87df95d317b62f5f5783ca27.patch";
      hash = lib.fakeHash;
    })
  ];

  outputs = [
    "out"
    "man"
    "dev"
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    glib
    bison
    flex
    asciidoc
    xmlto
    docbook_xml_dtd_45
    docbook_xsl
  ]
  ++ lib.optionals enablePython [
    swig
    pythonPackages.setuptools
    ensureNewerSourcesForZipFilesHook
  ];

  buildInputs = [
    glib
    elfutils
  ]
  ++ lib.optional enablePython python;

  configureFlags = [
    (lib.enableFeature enablePython "python-bindings")
    (lib.enableFeature enablePython "python-plugins")
    (lib.enableFeature (stdenv.hostPlatform == stdenv.buildPlatform) "debug-info")
  ];

  # For cross-compilation of Python bindings
  makeFlags = [ "CFLAGS=-Wno-error=stringop-truncation -Wno-error=null-dereference" ];

  enableParallelBuilding = true;

  meta = {
    description = "Babeltrace /ˈbæbəltreɪs/ is an open-source trace manipulation toolkit";
    homepage = "https://babeltrace.org";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ wentasah ];
    mainProgram = "babeltrace2";
    platforms = lib.platforms.all;
  };
}

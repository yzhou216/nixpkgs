{
  lib,
  stdenv,
  fetchFromGitHub,
  appstream,
  biblesync,
  cmake,
  desktop-file-utils,
  docbook2x,
  docbook_xml_dtd_412,
  glib,
  icu,
  intltool,
  itstool,
  libuuid,
  libxml2,
  libxslt,
  minizip,
  pkg-config,
  speechd-minimal,
  sqlite,
  sword,
  webkitgtk_4_1,
  wrapGAppsHook3,
  yelp-tools,
  zip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xiphos";
  version = "4.5.0";

  src = fetchFromGitHub {
    owner = "crosswire";
    repo = "xiphos";
    tag = finalAttrs.version;
    hash = "sha256-yZEdyjFcWchUOXqU94BC6KAcZRbVUkOEqe2umCnuq2E=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    appstream
    cmake
    desktop-file-utils # for desktop-file-validate
    docbook2x
    docbook_xml_dtd_412
    intltool
    itstool
    libuuid # For uuidgen when building help epubs
    libxslt
    pkg-config
    wrapGAppsHook3
    yelp-tools # for yelp-build
    zip # for building help epubs
  ];

  buildInputs = [
    biblesync
    glib
    icu
    libuuid
    libxml2
    minizip
    speechd-minimal
    sqlite
    sword
    webkitgtk_4_1
  ];

  cmakeFlags = [
    "-DGTKTVEDITOR=ON"
  ];

  preConfigure = ''
    # The build script won't continue without the version saved locally.
    echo "${finalAttrs.version}" > cmake/source_version.txt

    export SWORD_HOME=${sword};
  '';

  meta = {
    description = "GTK Bible study tool";
    longDescription = ''
      Xiphos (formerly known as GnomeSword) is a Bible study tool
      written for Linux, UNIX, and Windows using GTK, offering a rich
      and featureful environment for reading, study, and research using
      modules from The SWORD Project and elsewhere.
    '';
    homepage = "https://www.xiphos.org/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ mBornand ];
    platforms = lib.platforms.linux;
  };
})

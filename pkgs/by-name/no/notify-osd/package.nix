{
  lib,
  stdenv,
  fetchzip,
  pkg-config,
  glib,
  libwnck,
  libnotify,
  libtool,
  dbus-glib,
  makeWrapper,
  gnome-common,
  gsettings-desktop-schemas,
  gtk3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "notify-osd";
  version = "0.9.35+20.04.20191129";

  src = fetchzip {
    url = "https://launchpad.net/ubuntu/+archive/primary/+files/notify-osd_${finalAttrs.version}.orig.tar.gz";
    sha256 = "sha256-aSU83HoWhHZtob8NFHFYNUIIZAecvQ/p0z62KMlQNCU=";
    stripRoot = false;
  };

  strictDeps = true;

  nativeBuildInputs = [
    glib # GLIB_GSETTINGS
    pkg-config
    makeWrapper
    libtool
    gnome-common
    gtk3 # AM_PATH_GTK_3_0
  ];

  buildInputs = [
    glib
    libwnck
    libnotify
    dbus-glib
    gsettings-desktop-schemas
  ];

  env = {
    NIX_CFLAGS_COMPILE = "-fpermissive";
  };

  # deprecated function: g_memdup
  postPatch = ''
    substituteInPlace src/stack.c \
      --replace-fail "g_memdup" "g_memdup2"
  '';

  preConfigure = ''
    NOCONFIGURE=1 ./autogen.sh
  '';

  configureFlags = [
    "--libexecdir=$(out)/bin"
  ];

  preFixup = ''
    wrapProgram "$out/bin/notify-osd" \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH"
  '';

  meta = {
    description = "Daemon that displays passive pop-up notifications";
    mainProgram = "notify-osd";
    homepage = "https://launchpad.net/notify-osd";
    license = lib.licenses.gpl3;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})

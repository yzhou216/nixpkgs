{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
  libtool,
  pkg-config,
  gnome-common,
  gtk-doc,
  gtk2,
  lua5_1,
  gobject-introspection,
}:
let
  lua = lua5_1;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "keybinder";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "kupferlauncher";
    repo = "keybinder";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-elL6DZtzCwAtoyGZYP0jAma6tHPks2KAtrziWtBENGU=";
  };

  nativeBuildInputs = [
    pkg-config
    autoconf
    automake
    gtk-doc # gtkdocize, run by autogen.sh
    libtool # libtoolize, run by autogen.sh
    gobject-introspection
  ];

  buildInputs = [
    gnome-common # autogen.sh m4 macros, found through ACLOCAL_PATH
    gtk2
    lua
  ];

  strictDeps = true;

  configureFlags = [ "--disable-python" ];

  preConfigure = ''
    ./autogen.sh --prefix="$out" $configureFlags
  '';

  meta = {
    description = "Library for registering global key bindings";
    longDescription = ''
      keybinder is a library for registering global keyboard shortcuts.
      Keybinder works with GTK-based applications using the X Window System.

      The library contains:

      * A C library, ``libkeybinder``
      * Gobject-Introspection (gir)  generated bindings
      * Lua bindings, ``lua-keybinder``
    '';
    homepage = "https://github.com/kupferlauncher/keybinder/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.bjornfor ];
  };
})

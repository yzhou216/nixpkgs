{
  lib,
  stdenv,
  fetchurl,
  gtk3,
  intltool,
  pkg-config,
  texinfo,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gxmessage";
  version = "3.4.3";

  src = fetchurl {
    url = "https://trmusson.dreamhosters.com/stuff/gxmessage-${finalAttrs.version}.tar.gz";
    sha256 = "db4e1655fc58f31e5770a17dfca4e6c89028ad8b2c8e043febc87a0beedeef05";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    intltool
    gtk3 # gtk-update-icon-cache
    texinfo # install-info
  ];
  buildInputs = [
    gtk3
  ];

  meta = {
    description = "GTK enabled dropin replacement for xmessage";
    homepage = "https://trmusson.dreamhosters.com/programs.html#gxmessage";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
    platforms = with lib.platforms; linux;
    mainProgram = "gxmessage";
  };
})

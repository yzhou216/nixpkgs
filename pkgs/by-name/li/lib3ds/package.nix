{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  unzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lib3ds";
  version = "1.3.0";

  src = fetchurl {
    url = "http://lib3ds.googlecode.com/files/lib3ds-${finalAttrs.version}.zip";
    sha256 = "1qr9arfdkjf7q11xhvxwzmhxqz3nhcjkyb8zzfjpz9jm54q0rc7m";
  };

  strictDeps = true;

  nativeBuildInputs = [ unzip ];

  # Shebang of lib3ds-config
  buildInputs = [ bashNonInteractive ];

  meta = {
    description = "Library for managing 3D-Studio Release 3 and 4 \".3DS\" files";
    homepage = "https://lib3ds.sourceforge.net/";
    license = lib.licenses.lgpl2Only;
    platforms = lib.platforms.unix;
  };
})

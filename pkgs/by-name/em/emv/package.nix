{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
}:

stdenv.mkDerivation {
  pname = "emv";
  version = "1.95";

  src = fetchurl {
    url = "http://www.i0i0.de/toolchest/emv";
    sha256 = "7e0e12afa45ef5ed8025e5f2c6deea0ff5f512644a721f7b1b95b63406a8f7ce";
  };

  strictDeps = true;

  # Shebang of bin/emv
  buildInputs = [ bashNonInteractive ];

  dontUnpack = true;

  installPhase = ''
    mkdir -pv $out/bin
    cp $src $out/bin/emv
    chmod +x $out/bin/emv
  '';

  meta = {
    homepage = "http://www.i0i0.de/toolchest/emv";
    description = "Editor Move: Rename files with your favourite text editor";
    license = lib.licenses.publicDomain;
    platforms = lib.platforms.unix;
    mainProgram = "emv";
  };
}

{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  git,
  ronn,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "automirror";
  version = "49";

  src = fetchFromGitHub {
    owner = "schlomo";
    repo = "automirror";
    rev = "v${finalAttrs.version}";
    sha256 = "1syyf7dcm8fbyw31cpgmacg80h7pg036dayaaf0svvdsk0hqlsch";
  };

  patchPhase = "sed -i s#/usr##g Makefile";

  strictDeps = true;

  nativeBuildInputs = [
    git
    ronn
  ];

  # Shebang of automirror
  buildInputs = [ bashNonInteractive ];

  installFlags = [ "DESTDIR=$(out)" ];

  meta = {
    homepage = "https://github.com/schlomo/automirror";
    description = "Automatic Display Mirror";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.all;
    mainProgram = "automirror";
  };
})

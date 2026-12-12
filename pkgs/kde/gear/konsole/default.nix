{
  bashNonInteractive,
  mkKdeDerivation,
  qtmultimedia,
  libssh,
}:
mkKdeDerivation {
  pname = "konsole";

  extraBuildInputs = [
    bashNonInteractive # Shebang of bin/konsoleprofile
    qtmultimedia

    libssh
  ];

  meta.mainProgram = "konsole";
}

{
  mkKdeDerivation,
  python3,
}:
mkKdeDerivation {
  pname = "kig";

  extraBuildInputs = [
    python3 # Shebang of bin/pykig.py
  ];
}

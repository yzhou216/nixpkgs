{
  bashNonInteractive,
  mkKdeDerivation,
  python3,
}:
mkKdeDerivation {
  pname = "kde-dev-scripts";

  extraBuildInputs = [
    bashNonInteractive # Shebangs of the shell scripts in bin/, e.g. bin/adddebug
    python3 # Shebangs of the python scripts in bin/, e.g. bin/grantlee_strings_extractor.py
  ];
}

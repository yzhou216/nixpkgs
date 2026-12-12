{
  bashNonInteractive,
  mkKdeDerivation,
}:
mkKdeDerivation {
  pname = "kate";

  extraBuildInputs = [
    bashNonInteractive # Shebang of bin/exec_inspect.sh
  ];
}

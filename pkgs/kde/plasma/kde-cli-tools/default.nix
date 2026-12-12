{
  bashNonInteractive,
  mkKdeDerivation,
  qtsvg,
}:
mkKdeDerivation {
  pname = "kde-cli-tools";

  extraBuildInputs = [
    bashNonInteractive # Shebangs of bin/kinfo and libexec/kf6/kdeeject
    qtsvg
  ];
}

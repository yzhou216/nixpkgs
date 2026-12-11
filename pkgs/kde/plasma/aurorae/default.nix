{
  bashNonInteractive,
  mkKdeDerivation,
  qttools,
}:
mkKdeDerivation {
  pname = "aurorae";

  patches = [
    # FIXME: upstream
    ./0001-follow-symlinks.patch
  ];

  extraBuildInputs = [
    bashNonInteractive # Shebang of libexec/plasma-apply-aurorae
    qttools
  ];
}

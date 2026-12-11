{
  qtModule,
  qtbase,
  qtdeclarative,
}:

qtModule {
  pname = "qtsensors";
  strictDeps = true;
  # qmake finds the Qt modules through QMAKEPATH, which the qtbase hook only
  # fills from nativeBuildInputs
  nativeBuildInputs = [ qtdeclarative ];
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
  ];
  outputs = [
    "out"
    "dev"
    "bin"
  ];
}

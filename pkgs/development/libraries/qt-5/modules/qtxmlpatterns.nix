{
  qtModule,
  qtbase,
  qtdeclarative,
}:

qtModule {
  pname = "qtxmlpatterns";
  strictDeps = true;
  # qmake finds the Qt modules through QMAKEPATH, which the qtbase hook only
  # fills from nativeBuildInputs
  nativeBuildInputs = [ qtdeclarative ];
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
  ];
  devTools = [
    "bin/xmlpatterns"
    "bin/xmlpatternsvalidator"
  ];
}

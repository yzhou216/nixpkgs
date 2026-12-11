{ qtModule, qtdeclarative }:

qtModule {
  pname = "qtquickcontrols2";
  strictDeps = true;
  # qmake finds the Qt modules through QMAKEPATH, which the qtbase hook only
  # fills from nativeBuildInputs; qtdeclarative also provides qmlcachegen
  nativeBuildInputs = [ qtdeclarative ];
  propagatedBuildInputs = [ qtdeclarative ];
  outputs = [
    "out"
    "dev"
    "bin"
  ];
}

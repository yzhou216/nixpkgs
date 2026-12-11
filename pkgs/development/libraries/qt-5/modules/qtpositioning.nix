{
  qtModule,
  qtbase,
  qtdeclarative,
  qtserialport,
  pkg-config,
  openssl,
}:

qtModule {
  pname = "qtpositioning";
  propagatedBuildInputs = [
    qtbase
    qtdeclarative
    qtserialport
  ];
  strictDeps = true;
  nativeBuildInputs = [
    pkg-config
    # qmake finds the Qt modules through QMAKEPATH, which the qtbase hook only
    # fills from nativeBuildInputs
    qtdeclarative
    qtserialport
  ];
  buildInputs = [ openssl ];
}

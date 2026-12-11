{
  qtModule,
  lib,
  qtbase,
  qtdeclarative,
}:

qtModule {
  pname = "qtpim";

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;
  # qmake finds the Qt modules through QMAKEPATH, which the qtbase hook only
  # fills from nativeBuildInputs
  nativeBuildInputs = [ qtdeclarative ];

  propagatedBuildInputs = [
    qtbase
    qtdeclarative
  ];

  qmakeFlags = [
    "CONFIG+=git_build"
  ];

  meta = {
    maintainers = with lib.maintainers; [ OPNA2608 ];
  };
}

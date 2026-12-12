{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  swig,
  # If we build the python packages, these two are not null
  buildPythonPackage ? null,
  lgpioWithoutPython ? null,
  # When building a python Packages, this specifies the python subproject - a
  # folder in the repository. The current options are:
  #
  # - <empty>
  # - PY_LGPIO
  # - PY_RGPIO
  #
  # Where an empty value means 'build the non python project'.
  pyProject ? "",
}:

let
  mkDerivation = if pyProject == "" then stdenv.mkDerivation else buildPythonPackage;
in
mkDerivation (finalAttrs: {
  pname = "lgpio";
  version = "0.2.2";
  format = if pyProject == "" then null else "setuptools";

  src = fetchFromGitHub {
    owner = "joan2937";
    repo = "lg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-92lLV+EMuJj4Ul89KIFHkpPxVMr/VvKGEocYSW2tFiE=";
  };

  # SWIG 4.5 no longer defines the Python 2 compatibility macros that the
  # typemaps use.  The patch touches only the Python bindings, so apply it only
  # when building them.
  patches = lib.optionals (pyProject == "PY_LGPIO") [
    # https://github.com/joan2937/lg/pull/45
    (fetchpatch {
      name = "lgpio-swig-4.5.patch";
      url = "https://github.com/joan2937/lg/commit/dc48771a3cca5fcd0ba7a4b2338ff8d911eebf1c.patch";
      hash = lib.fakeHash;
    })
  ];

  nativeBuildInputs = lib.optionals (pyProject == "PY_LGPIO") [
    swig
  ];

  env.NIX_CFLAGS_COMPILE = "-std=gnu17";

  preConfigure = lib.optionalString (pyProject != "") ''
    cd ${pyProject}
  '';
  # Emulate ldconfig when building the C API
  postConfigure = lib.optionalString (pyProject == "") ''
    substituteInPlace Makefile \
      --replace-fail ldconfig 'echo ldconfig'
  '';

  preBuild = lib.optionalString (pyProject == "PY_LGPIO") ''
    swig -python lgpio.i
  '';

  buildInputs = [
    lgpioWithoutPython
  ];

  makeFlags = [
    "prefix=$(out)"
    "CROSS_PREFIX=${stdenv.cc.targetPrefix}"
  ];

  meta = {
    description = "Linux C libraries and Python modules for manipulating GPIO";
    homepage = "https://github.com/joan2937/lg";
    license = lib.licenses.unlicense;
    maintainers = with lib.maintainers; [ doronbehar ];
    platforms = lib.platforms.linux;
  };
})

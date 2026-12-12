{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  unstableGitUpdater,
  poetry-core,
  pdfrw,
  reportlab,
  rmscene,
  svglib,
  xdg,
}:

buildPythonPackage {
  pname = "rmrl";
  version = "0.2.1-unstable-2023-06-01";

  pyproject = true;

  src = fetchFromGitHub {
    owner = "benneti";
    repo = "rmrl";
    rev = "e6f20322c80c6551174da1826c78261dfb3b74fe";
    hash = "sha256-jGWYrw6kcNSb4zhyCjap3l8+YCdOkk5kb5UCiBgW8u0=";
  };

  # pkg_resources is gone from setuptools 82 and later
  postPatch = ''
    substituteInPlace rmrl/constants.py \
      --replace-fail "import pkg_resources" "import importlib.metadata" \
      --replace-fail "pkg_resources.get_distribution('rmrl').version" "importlib.metadata.version('rmrl')" \
      --replace-fail "pkg_resources.DistributionNotFound" "importlib.metadata.PackageNotFoundError"
  '';

  nativeBuildInputs = [
    poetry-core
  ];

  pythonRelaxDeps = [
    "reportlab"
    "rmscene"
    "svglib"
    "xdg"
  ];

  propagatedBuildInputs = [
    pdfrw
    reportlab
    rmscene
    svglib
    xdg
  ];

  # upstream has no tests
  doCheck = false;

  pythonImportsCheck = [
    "rmrl"
    "rmrl.render"
  ];

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Render reMarkable documents to PDF";
    homepage = "https://github.com/benneti/rmrl";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}

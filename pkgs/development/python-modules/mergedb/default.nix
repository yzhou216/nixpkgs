{
  lib,
  buildPythonPackage,
  colorama,
  fetchPypi,
  jinja2,
  pytestCheckHook,
  pyyaml,
  setuptools-scm,
}:

buildPythonPackage rec {
  pname = "mergedb";
  version = "0.1.1";
  format = "setuptools";

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-IDTBjcojRWxbFmtj2UMAvNjsnzhubNY5wvZuFBwDE/k=";
  };

  # pkg_resources is no longer part of setuptools
  postPatch = ''
    substituteInPlace mergedb/__init__.py \
      --replace-fail \
        "from pkg_resources import get_distribution, DistributionNotFound" \
        "from importlib.metadata import version, PackageNotFoundError" \
      --replace-fail "get_distribution(__name__).version" "version(__name__)" \
      --replace-fail "except DistributionNotFound:" "except PackageNotFoundError:"
  '';

  nativeBuildInputs = [ setuptools-scm ];

  propagatedBuildInputs = [
    pyyaml
    colorama
    jinja2
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "mergedb" ];

  meta = {
    description = "Tool/library for deep merging YAML files";
    mainProgram = "mergedb";
    homepage = "https://github.com/graysonhead/mergedb";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ graysonhead ];
  };
}

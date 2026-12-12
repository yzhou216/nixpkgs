{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
  pytest-cov-stub,
}:

buildPythonPackage (finalAttrs: {
  pname = "tstr";
  version = "0.4.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ilotoki0804";
    repo = "tstr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vQ+PNbcrBRSskQDRwD++135SEIzbYKHDcy87Qj2oMNg=";
  };

  build-system = [ hatchling ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov-stub
  ];

  disabledTests = [
    # Asserts CPython's own t-string parsing, which keeps the whitespace before
    # "=" in Interpolation.expression since 3.14.8:
    # https://github.com/python/cpython/issues/154719
    "test_debug_specifier"
  ];

  pythonImportsCheck = [ "tstr" ];

  meta = {
    description = "Backports of various template string utilities";
    homepage = "https://github.com/ilotoki0804/tstr";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ sigmanificient ];
  };
})

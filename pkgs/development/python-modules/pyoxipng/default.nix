{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  rustPlatform,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "pyoxipng";
  version = "9.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "nfrasser";
    repo = "pyoxipng";
    tag = "v${version}";
    hash = "sha256-aVya+0+X2p0VaWCZTxVlVUFFlqkqZ7A2lJjhxiXAgrE=";
  };

  patches = [
    # libdeflate-sys 1.24.0 bundles a libdeflate that uses the "evex512"
    # target attribute, which GCC 16 dropped; 1.25 has the fix
    # https://github.com/ebiggers/libdeflate/commit/6bb493615b0ef35c98fc4aa4ec04f448788db6a5
    ./update-libdeflate-gcc-16.patch
  ];

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit src patches;
    hash = lib.fakeHash;
  };

  nativeBuildInputs = with rustPlatform; [
    cargoSetupHook
    maturinBuildHook
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "oxipng" ];

  meta = {
    description = "Python wrapper for multithreaded PNG optimizer oxipng";
    homepage = "https://github.com/nfrasser/pyoxipng";
    changelog = "https://github.com/nfrasser/pyoxipng/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ undefined-landmark ];
  };
}

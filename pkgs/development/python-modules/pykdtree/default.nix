{
  lib,
  stdenv,
  buildPythonPackage,
  fetchPypi,

  # build-system
  cython,
  numpy,
  setuptools,

  # native dependencies
  openmp,

  # tests
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "pykdtree";
  version = "1.4.3";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-2Rh5MP+4yCLFJZW2SUi0c0ZpTuKknicCQgtY90PXhvU=";
  };

  nativeBuildInputs = [
    cython
    numpy
    setuptools
  ];

  # GCC links -lgomp against its own libgomp; LLVM's openmp would shadow it
  # with its libgomp compatibility symlink, which aborts in GOMP_parallel on
  # aarch64-linux.
  buildInputs = lib.optionals stdenv.cc.isClang [ openmp ];

  propagatedBuildInputs = [ numpy ];

  preCheck = ''
    # make sure we don't import pykdtree from the source tree
    mv pykdtree/test_tree.py .
    rm -rf pykdtree
  '';

  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    description = "kd-tree implementation for fast nearest neighbour search in Python";
    homepage = "https://github.com/storpipfugl/pykdtree";
    license = lib.licenses.lgpl3;
    maintainers = with lib.maintainers; [ psyanticy ];
  };
}

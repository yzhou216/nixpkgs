{
  lib,
  stdenv,
  buildPythonPackage,
  espeak-ng,
  onnxruntime-native,
  piper-phonemize-native,
  pybind11,
  setuptools,
}:

buildPythonPackage {
  inherit (piper-phonemize-native) pname version src;
  pyproject = true;

  nativeBuildInputs = [
    pybind11
    setuptools
  ];

  buildInputs = [
    espeak-ng
    onnxruntime-native
    piper-phonemize-native
  ];

  # coredump in onnxruntime::logging::Logger& onnxruntime::logging::LoggingManager::DefaultLogger()
  pythonImportsCheck = lib.optionals stdenv.hostPlatform.isx86 [ "piper_phonemize" ];

  # no tests
  doCheck = false;

  # setup.py carries the version of the Python bindings (1.2.0), which is
  # not updated in tandem with the repository's release tags
  dontCheckPythonMetadata = true;

  meta = {
    description = "Phonemization library used by Piper text to speech system";
    inherit (piper-phonemize-native.meta) homepage license maintainers;
  };
}

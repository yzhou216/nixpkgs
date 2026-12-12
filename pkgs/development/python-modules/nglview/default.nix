{
  lib,
  buildPythonPackage,
  fetchPypi,
  pythonRelaxDepsHook,
  notebook,
  ipywidgets,
  ipykernel,
  numpy,
  jupyter-packaging,
  jupyter-core,
  notebook-shim,
  setuptools-scm,
  writableTmpDirAsHomeHook,
  pytestCheckHook,
  mock,
  pillow,
  ase,
}:
buildPythonPackage rec {
  pname = "nglview";
  version = "4.0.1";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-HhW4Gbn4raPlIeWH0kzDdUVzIDzJnuXYAc7yjZkoZaU=";
  };

  # 4.0.1 announces version 4.0 of the frontend but still ships the 3.1.5 one,
  # which JupyterLab then refuses to load the widgets from.
  # https://github.com/nglviewer/nglview/issues/1181
  postPatch = ''
    substituteInPlace nglview/_frontend.py \
      --replace-fail "__frontend_version__ = '4.0'" "__frontend_version__ = '3.1.5'"
  '';

  nativeBuildInputs = [
    pythonRelaxDepsHook
  ];

  # NGLview demands numpy < 2.3, but nixpkgs ships >= 2.4
  pythonRelaxDeps = [ "numpy" ];

  build-system = [
    jupyter-packaging
    jupyter-core
    notebook-shim
    setuptools-scm
    writableTmpDirAsHomeHook
  ];

  dependencies = [
    notebook
    ipywidgets
    ipykernel
    numpy
  ];

  pythonImportsCheck = [ "nglview" ];

  nativeCheckInputs = [
    pytestCheckHook
    mock
    pillow
    ase
  ];

  disabledTests = [
    # requires parmed
    "test_show_schrodinger"
    # requires older moviepy
    "test_movie_maker"
  ];

  meta = {
    description = "IPython/Jupyter widget to interactively view molecular structures and trajectories";
    homepage = "https://github.com/nglviewer/nglview";
    changelog = "https://github.com/nglviewer/nglview/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
  };
}

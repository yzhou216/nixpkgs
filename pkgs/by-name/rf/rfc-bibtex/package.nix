{
  lib,
  fetchFromGitHub,
  python3,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "rfc-bibtex";
  version = "0.3.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "iluxonchik";
    repo = "rfc-bibtex";
    tag = finalAttrs.version;
    hash = "sha256-bPCNQqiG50vWVFA6J2kyxftwsXunHTNBdSkoIRYkb0s=";
  };

  # NotImplemented, as returned by None.__ne__, can no longer be used as a
  # boolean since Python 3.14
  postPatch = ''
    substituteInPlace rfc_bibtex/rfc_bibtex.py \
      --replace-fail "filter(None.__ne__, " "filter(lambda entry: entry is not None, "
  '';

  build-system = with python3.pkgs; [ setuptools ];

  nativeCheckInputs = with python3.pkgs; [
    pytestCheckHook
    vcrpy
  ];

  pythonImportsCheck = [
    "rfc_bibtex"
  ];

  meta = {
    homepage = "https://github.com/iluxonchik/rfc-bibtex/";
    description = "Generate Bibtex entries for IETF RFCs and Internet-Drafts";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ teto ];
    mainProgram = "rfcbibtex";
  };
})

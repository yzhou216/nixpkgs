{
  lib,
  fetchFromGitHub,
  stdenv,
  findlib,
  ocaml,
  lem,
}:

stdenv.mkDerivation rec {
  pname = "ocaml${ocaml.version}-linksem";
  version = "0.8";

  src = fetchFromGitHub {
    owner = "rems-project";
    repo = "linksem";
    rev = version;
    hash = "sha256-7/YfDK3TruKCckMzAPLRrwBkHRJcX1S+AzXHWRxkZPA=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    findlib
    ocaml
    lem # Generates the OCaml sources from the .lem files
  ];

  # lem.mk also needs lem in OCAMLPATH (ocamlfind query lem)
  propagatedBuildInputs = [ lem ];

  createFindlibDestdir = true;

  meta = {
    homepage = "https://github.com/rems-project/linksem";
    description = "Formalisation of substantial parts of ELF linking and DWARF debug information";
    maintainers = [ ];
    license = lib.licenses.bsd2;
    platforms = ocaml.meta.platforms;
    broken = !(lib.versionAtLeast ocaml.version "4.07");
  };
}

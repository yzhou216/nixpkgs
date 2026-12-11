{
  stdenv,
  lib,
  fetchFromGitHub,
  perl,
  gmp,
  mpfr,
  ppl,
  ocaml,
  findlib,
  camlidl,
  mlgmpidl,
  flint,
  pplite,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ocaml${ocaml.version}-apron";
  version = "0.9.15";
  src = fetchFromGitHub {
    owner = "antoinemine";
    repo = "apron";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gHLCurydxX1pS66DTAWUJGl9Yqu9RWRjkZh6lXzM7YY=";
  };

  nativeBuildInputs = [
    ocaml
    findlib
    perl
    # Configure runs camlidl and gives up on OCaml support when it is not on
    # PATH.  It stays in propagatedBuildInputs because configure also runs
    # `ocamlfind query camlidl` and dependents compile the generated stubs.
    camlidl
  ];
  buildInputs = [
    gmp
    ppl
    flint
    pplite
  ];
  propagatedBuildInputs = [
    camlidl
    mlgmpidl
    mpfr
  ];

  strictDeps = true;

  outputs = [
    "out"
    "dev"
  ];

  configurePhase = ''
    runHook preConfigure
    ./configure -prefix $out ${lib.optionalString stdenv.hostPlatform.isDarwin "--no-strip"}
    mkdir -p $out/lib/ocaml/${ocaml.version}/site-lib/stublibs
    runHook postConfigure
  '';

  postInstall = ''
    mkdir -p $dev/lib
    mv $out/lib/ocaml $dev/lib/
  '';

  meta = {
    license = lib.licenses.lgpl21;
    homepage = "https://github.com/antoinemine/apron";
    maintainers = [ lib.maintainers.vbgl ];
    description = "Numerical abstract domain library";
    inherit (ocaml.meta) platforms;
  };
})

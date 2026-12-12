{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  dlib,
  gsl,
  mpfr,
  perl,
  python3,
  bashNonInteractive,
}:
stdenv.mkDerivation rec {
  pname = "viennarna";
  version = "2.7.2";

  src = fetchurl {
    url = "https://www.tbi.univie.ac.at/RNA/download/sourcecode/2_7_x/ViennaRNA-${version}.tar.gz";
    hash = "sha256-GrX0pPdvyFoiQ1RgiORfXYXy16VsxlbpabAFzOm/q18=";
  };

  # use nixpkgs dlib sources instead of bundled ones
  # using dlib-19.24.8 fixes the build with modern compilers (such as clang-19)
  postPatch = ''
    rm -rf ./src/dlib-19.24
    cp -a ${dlib.src} ./src/dlib-19.24
    find ./src/dlib-19.24 -type d -exec chmod +w {} \;
  '';

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    perl # Found by configure on PATH for the Perl bindings
    python3 # Found by configure on PATH for the Python bindings
  ];

  buildInputs = [
    gsl
    mpfr
    perl
    python3
    bashNonInteractive # Shebang of bin/RNAconsensus
  ];

  configureFlags = [
    "--with-cluster"
    "--with-kinwalker"
  ];

  meta = {
    description = "Prediction and comparison of RNA secondary structures";
    homepage = "https://www.tbi.univie.ac.at/RNA/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ prusnak ];
    platforms = lib.platforms.unix;
  };
}

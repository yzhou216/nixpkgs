{
  stdenv,
  lib,
  bashNonInteractive,
  fetchsvn,
  readline,
  ncurses,
  bison,
  libtool,
  gmp,
  mpfr,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mathemagix";
  version = "11229";

  src = fetchsvn {
    url = "https://subversion.renater.fr/anonscm/svn/mmx/";
    rev = finalAttrs.version;
    hash = "sha256-JSjgvbOjV/66wjFpLGI1vCTvNGdYX48JTGGvWdBzQm8=";
  };

  strictDeps = true;

  buildInputs = [
    # for the shebangs of bin/algebramix-config and the other bin/*config scripts
    bashNonInteractive
    gmp
    libtool
    mpfr
    ncurses
    readline
  ];

  nativeBuildInputs = [
    bison
  ];

  configureFlags = lib.optionals stdenv.hostPlatform.isx86_64 [ "--enable-simd=sse2" ];

  preConfigure = ''
    export HOME="$PWD"
  '';

  # The bin/autoglue, bin/automagix, bin/mmx-* and bin/tm-* scripts run this
  # package's own interpreter, so resolve it to the installed path.
  postFixup = ''
    for script in autoglue automagix mmx-operate mmx-replace mmx-search \
      tm-operate tm-replace tm-search; do
      substituteInPlace "$out/bin/$script" \
        --replace-fail '#!/usr/bin/env mmx-light' "#!$out/bin/mmx-light"
    done
  '';

  meta = {
    description = "Free computer algebra and analysis system consisting of a high level language with a compiler and a series of mathematical libraries";
    homepage = "https://www.mathemagix.org/";
    license = lib.licenses.gpl3Only;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})

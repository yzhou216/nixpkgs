{
  lib,
  stdenv,
  racket-minimal,
  libffi,
  ncurses,
}:

stdenv.mkDerivation {
  pname = "racket-bc";
  inherit (racket-minimal) version src;

  # Racket BC is written in C and does not use Chez Scheme.  Delete the
  # pre-built Chez Scheme boot files so that nothing can use them.
  postPatch = ''
    rm -r src/ChezScheme/boot
  '';

  buildInputs = [
    libffi
    ncurses
  ];

  preConfigure = ''
    mkdir src/build
    cd src/build
  '';

  configureScript = "../configure";

  configureFlags = [
    "--enable-bconly"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Unix-style installation, which allows --prefix
    "--enable-xonx"
  ];

  enableParallelBuilding = true;

  meta = {
    description = "Racket implementation written in C, used to bootstrap Chez Scheme";
    longDescription = ''
      Racket BC ("before Chez") is the Racket implementation that was the
      default before Racket 8.0.  It is built from C sources alone, so it can
      run the Racket package cs-bootstrap, which simulates enough of Chez
      Scheme to compile the Chez Scheme compiler into boot files.
    '';
    homepage = "https://racket-lang.org/";
    license = with lib.licenses; [
      asl20
      mit
      lgpl3Plus
    ];
    maintainers = with lib.maintainers; [ yiyu ];
    mainProgram = "racket";
    platforms = lib.platforms.unix;
  };
}

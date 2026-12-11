{
  apacheHttpd,
  ensureNewerSourcesForZipFilesHook,
  fetchFromGitHub,
  lib,
  libintl,
  nix-update-script,
  python3,
  stdenv,
}:

let
  pythonEnv = python3.withPackages (
    ps: with ps; [
      distutils
      packaging
      setuptools
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mod_python";
  version = "3.5.0.7";

  src = fetchFromGitHub {
    owner = "grisha";
    repo = "mod_python";
    tag = finalAttrs.version;
    hash = "sha256-8LbkwbY5vsRQhbqkXytBxM+MVMtnwRa61nrKHbI4Vtg=";
  };

  patches = [ ./install.patch ];

  installFlags = [
    "LIBEXECDIR=$(out)/modules"
    "BINDIR=$(out)/bin"
  ];

  nativeBuildInputs = [
    ensureNewerSourcesForZipFilesHook
    apacheHttpd
    # configure looks up python3 and apxs from PATH and imports distutils
    pythonEnv
  ];

  buildInputs = [
    apacheHttpd
    pythonEnv
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libintl
  ];

  strictDeps = true;

  passthru = {
    inherit apacheHttpd;
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://modpython.org/";
    changelog = "https://github.com/grisha/mod_python/blob/master/NEWS";
    description = "Apache module that embeds the Python interpreter within the server";
    mainProgram = "mod_python";
    platforms = lib.platforms.unix;
    license = lib.licenses.asl20;
    maintainers = [ ];
    broken = stdenv.hostPlatform.isDarwin;
  };
})

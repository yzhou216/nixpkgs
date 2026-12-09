{
  stdenv,
  lib,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  bashNonInteractive,
  bzip2,
  libarchive,
  libconfuse,
  libintl,
  libsodium,
  xz,
  zlib,
  coreutils,
  dosfstools,
  mtools,
  unzip,
  zip,
  which,
  xdelta,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fwup";
  version = "1.17.2";

  src = fetchFromGitHub {
    owner = "fwup-home";
    repo = "fwup";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ezNLeDsHW9fCuRJlw7h2W/SSHsY3xmy5ppy2dBQ/cjQ=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    bashNonInteractive # Shebang of img2fwup
    bzip2
    libarchive
    libconfuse
    libintl # -lintl in Libs of libconfuse.pc
    libsodium
    xz
    zlib
  ];

  propagatedBuildInputs = [
    coreutils
    unzip
    zip
  ]
  ++ lib.optionals finalAttrs.finalPackage.doCheck [
    mtools
    dosfstools
  ];

  nativeCheckInputs = [
    dosfstools
    mtools
    unzip
    zip
    which
    xdelta
  ];

  doCheck = !stdenv.hostPlatform.isDarwin;

  meta = {
    changelog = "https://github.com/fwup-home/fwup/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Configurable embedded Linux firmware update creator and runner";
    homepage = "https://github.com/fwup-home/fwup";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.georgewhewell ];
    platforms = lib.platforms.all;
  };
})

{
  stdenv,
  fetchurl,
  lib,
  bashNonInteractive,
  openssl,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yate";
  version = "6.4.0-1";

  src = fetchurl {
    url = "http://voip.null.ro/tarballs/yate${lib.versions.major finalAttrs.version}/yate-${finalAttrs.version}.tar.gz";
    hash = "sha256-jCPca/+/jUeNs6hZZLUBl3HI9sms9SIPNGVRanSKA7A=";
  };

  strictDeps = true;

  # TODO zaptel ? postgres ?
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    bashNonInteractive # Shebangs of the scripts in share/yate/scripts
    openssl
  ];

  # /dev/null is used when linking which is a impure path for the wrapper
  postPatch = ''
    patchShebangs configure
    substituteInPlace configure --replace ",/dev/null" ""
  '';

  enableParallelBuilding = false; # fails to build if true

  # --unresolved-symbols=ignore-in-shared-libs makes ld no longer find --library=yate? Why?
  preBuild = ''
    export NIX_LDFLAGS="-L$TMP/yate $NIX_LDFLAGS"
    find . -type f -iname Makefile | xargs sed -i \
      -e 's@-Wl,--unresolved-symbols=ignore-in-shared-libs@@' \
      -e 's@-Wl,--retain-symbols-file@@'
  '';

  # yate-config runs on the build platform, so patch it before the fixup
  # phase patches the other scripts for the host.
  postInstall = ''
    patchShebangs --build $out/bin/yate-config
  '';

  meta = {
    description = "Yet another telephony engine";
    homepage = "https://yate.ro/";
    # Yate's license is GPL with an exception for linking with
    # OpenH323 and PWlib (licensed under MPL).
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
    platforms = [
      "i686-linux"
      "x86_64-linux"
    ];
  };

})

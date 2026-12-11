{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  pcre2,
  python3,
  openssl,
  cmake,
  pkg-config,
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "3proxy";
  version = "1.0.4";

  src = fetchFromGitHub {
    owner = "3proxy";
    repo = "3proxy";
    tag = finalAttrs.version;
    sha256 = "sha256-E6tKBr1eOLuKJhcuC2V4ymePXQc0qrO1RHF91JYkNUE=";
  };

  buildInputs = [
    bashNonInteractive # Shebangs of bin/add3proxyuser and etc/init.d/3proxy
    pcre2
    openssl
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  strictDeps = true;

  nativeCheckInputs = [ python3 ];

  doCheck = true;

  checkPhase = ''
    runHook preCheck
    python3 ../tests/run.py -v
    runHook postCheck
  '';

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail " /Library" " Library" \
      --replace-fail " /etc" " etc" \
      --replace-fail " /opt" " opt" \
      --replace-fail "/usr" "usr"
  '';

  passthru.tests = {
    smoke-test = nixosTests._3proxy;
  };

  meta = {
    description = "Tiny free proxy server";
    homepage = "https://github.com/3proxy/3proxy";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ misuzu ];
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "3proxy" finalAttrs.version;
  };
})

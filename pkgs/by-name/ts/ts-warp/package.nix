{
  bashNonInteractive,
  fetchFromGitHub,
  lib,
  stdenv,
  which,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ts-warp";
  version = "1.5.11";

  src = fetchFromGitHub {
    owner = "mezantrop";
    repo = "ts-warp";
    tag = finalAttrs.version;
    hash = "sha256-izSQ7VsI+zuX9t2GMjyb5JaXnfkXIGPSf1QUHwaiHvY=";
  };

  strictDeps = true;

  nativeBuildInputs = [ which ];

  # Shebangs of ts-warp_autofw.sh and the etc/ts-warp*.sh scripts
  buildInputs = [ bashNonInteractive ];

  env.PREFIX = "$(out)";

  meta = {
    description = "Transparent proxy server and traffic wrapper";
    homepage = "https://github.com/mezantrop/ts-warp";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
    changelog = "https://github.com/mezantrop/ts-warp/blob/${finalAttrs.version}/CHANGELOG.md";
    maintainers = with lib.maintainers; [ heywoodlh ];
    mainProgram = "ts-warp";
  };
})

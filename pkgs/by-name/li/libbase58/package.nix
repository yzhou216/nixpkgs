{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libgcrypt,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libbase58";
  version = "0.1.4";

  src = fetchFromGitHub {
    owner = "bitcoin";
    repo = "libbase58";
    rev = "v${finalAttrs.version}";
    hash = "sha256-CU55V89GbcYnrhwTPFMd13EGeCk/x9nQswUZ2JsYsUU=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    libgcrypt # AM_PATH_LIBGCRYPT
  ];

  buildInputs = [ libgcrypt ];

  configureFlags = [ "--with-libgcrypt-prefix=${lib.getDev libgcrypt}" ];

  meta = {
    description = "C library for Bitcoin's base58 encoding";
    homepage = "https://github.com/bitcoin/libbase58";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nagy ];
    mainProgram = "base58";
    platforms = lib.platforms.all;
  };
})

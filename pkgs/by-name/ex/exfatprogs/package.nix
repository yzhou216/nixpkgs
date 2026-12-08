{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  autoreconfHook,
  file,
  bashNonInteractive,
  util-linux,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "exfatprogs";
  version = "1.4.5";

  src = fetchFromGitHub {
    owner = "exfatprogs";
    repo = "exfatprogs";
    tag = finalAttrs.version;
    hash = "sha256-cS4yOt8tazRp2+gAGKh9dk3FxkuelQnkeZZWWrDDGhs=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
    file
  ];

  buildInputs = [
    bashNonInteractive # Shebang of exfat-uctbl2bin.sh
    util-linux
  ];

  outputs = [
    "out"
    "man"
  ];

  meta = {
    description = "exFAT filesystem userspace utilities";
    homepage = "https://github.com/exfatprogs/exfatprogs";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ yuannan ];
    platforms = lib.platforms.linux;
  };
})

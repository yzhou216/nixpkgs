{
  lib,
  stdenv,
  fetchFromSourcehut,
  lua5_5,
  pandoc,
}:

let
  lua = lua5_5;
  luaPackages = lua.pkgs;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "fennel-ls";
  version = "0.2.4";

  src = fetchFromSourcehut {
    owner = "~xerool";
    repo = "fennel-ls";
    rev = finalAttrs.version;
    hash = "sha256-RIkwL/nF0LwQZOXlUidyQVfRWuFBO5TobNTZrUFuJ64=";
  };
  buildInputs = [
    lua # Shebang of the installed fennel-ls script
    luaPackages.fennel
  ];
  nativeBuildInputs = [
    pandoc
    lua # runs the vendored ./fennel in buildPhase
  ];
  makeFlags = [ "PREFIX=$(out)" ];
  installFlags = [ "PREFIX=$(out)" ];

  strictDeps = true;

  meta = {
    description = "Language server for intelligent editing of the Fennel Programming Language";
    homepage = "https://git.sr.ht/~xerool/fennel-ls/";
    license = lib.licenses.mit;
    changelog = "https://git.sr.ht/~xerool/fennel-ls/refs/${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      luftmensch-luftmensch
      yisraeldov
    ];
    inherit (lua.meta) platforms;
    mainProgram = "fennel-ls";
  };
})

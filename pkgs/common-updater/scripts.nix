{
  lib,
  stdenv,
  makeWrapper,
  bashNonInteractive,
  coreutils,
  diffutils,
  git,
  gnugrep,
  gnused,
  jq,
  nix,
  python3Packages,
}:

stdenv.mkDerivation {
  name = "common-updater-scripts";

  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    python3Packages.wrapPython
  ];

  # Shebangs of the wrapped bash scripts
  buildInputs = [ bashNonInteractive ];

  pythonPath = [
    python3Packages.beautifulsoup4
    python3Packages.requests
  ];

  dontUnpack = true;

  installPhase = ''
    mkdir -p $out/bin
    cp ${./scripts}/* $out/bin

    # wrap non python scripts
    for f in $out/bin/*; do
      if ! (head -n1 "$f" | grep -q '#!.*/env.*\(python\|pypy\)'); then
        wrapProgram $f --prefix PATH : ${
          lib.makeBinPath [
            coreutils
            diffutils
            git
            gnugrep
            gnused
            jq
            nix
          ]
        }
      fi
    done

    # wrap python scripts
    makeWrapperArgs+=( --prefix PATH : "${lib.makeBinPath [ nix ]}" )
    wrapPythonPrograms
  '';
}

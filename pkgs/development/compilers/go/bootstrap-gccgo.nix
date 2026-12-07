{
  lib,
  stdenv,
  fetchurl,
  buildPackages,
}:

# Starting with Go 1.22, building Go 1.N needs Go 1.M or newer, where M is
# N - 2 rounded down to an even number, so Go 1.26 and 1.27 need Go 1.24.
# gccgo implements Go 1.18, which builds Go 1.21, the last release that needs
# only Go 1.17.  Go 1.21 then builds Go 1.23, which builds Go 1.24.
let
  mkGoBootstrap =
    {
      version,
      hash,
      goroot,
    }:
    stdenv.mkDerivation {
      pname = "go-bootstrap";
      inherit version;

      src = fetchurl {
        url = "https://go.dev/dl/go${version}.src.tar.gz";
        inherit hash;
      };

      strictDeps = true;

      env = {
        GOROOT_BOOTSTRAP = goroot;
        # Bootstrap toolchain only builds the next Go release, which needs no cgo
        CGO_ENABLED = 0;
      };

      buildPhase = ''
        runHook preBuild
        export GOCACHE=$TMPDIR/go-cache
        pushd src
        bash make.bash
        popd
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/go
        cp -a bin pkg src go.env VERSION $out/share/go
        runHook postInstall
      '';

      __structuredAttrs = true;

      meta = {
        description = "Go bootstrap toolchain built from source";
        homepage = "https://go.dev/";
        license = lib.licenses.bsd3;
        teams = [ lib.teams.golang ];
      };
    };

  go121 = mkGoBootstrap {
    version = "1.21.13";
    hash = "sha256-cfsxYGod5I0SnVkehxemPgxVZf+6CaJOqfiZoTIUw00=";
    goroot = "${buildPackages.gccgo}";
  };

  go123 = mkGoBootstrap {
    version = "1.23.12";
    hash = "sha256-4czpN5ok6JVxSkEsfd0VfSYU2e2+g6hESbbhhAtPEiY=";
    goroot = "${go121}/share/go";
  };
in
mkGoBootstrap {
  version = "1.24.13";
  hash = "sha256-Y5piBMJIaxN98etueO4+0Dj5h30OS1pGXnlqIVP4WNc=";
  goroot = "${go123}/share/go";
}

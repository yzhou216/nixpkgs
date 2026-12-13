{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
  zfs,
}:

stdenv.mkDerivation {
  pname = "easysnap";
  version = "0-unstable-2022-06-03";

  src = fetchFromGitHub {
    owner = "sjau";
    repo = "easysnap";
    rev = "5f961442315a6f7eb8ca5b705bd52fe1e6d7dc42";
    sha256 = "sha256-jiKdpwuw0Oil0sxUr/3KJ6Nbfxh8DvBei0yy0nRM+Vs=";
  };

  strictDeps = true;

  # Shebangs of bin/easysnap and bin/easysnapRecv
  buildInputs = [ bashNonInteractive ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp easysnap* $out/bin/

    for i in $out/bin/*; do
      substituteInPlace $i \
        --replace-fail zfs ${lib.getExe zfs}
    done

    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/sjau/easysnap";
    description = "Customizable ZFS Snapshotting tool with zfs send/recv pulling";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ sjau ];
  };

}

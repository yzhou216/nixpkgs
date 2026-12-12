{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  gwenhywfar,
  pcsclite,
  zlib,
}:

let
  inherit ((import ./sources.nix).libchipcard) hash releaseId version;
in
stdenv.mkDerivation rec {
  pname = "libchipcard";
  inherit version;

  src = fetchurl {
    url = "https://www.aquamaniac.de/rdm/attachments/download/${releaseId}/libchipcard-${version}.tar.gz";
    inherit hash;
  };

  strictDeps = true;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    gwenhywfar
    pcsclite
    zlib
  ];

  makeFlags = [ "crypttokenplugindir=$(out)/lib/gwenhywfar/plugins/ct" ];

  # chipcard-config runs on the build platform
  postFixup = ''
    patchShebangs --build $out/bin/chipcard-config
  '';

  meta = {
    description = "Library for access to chipcards";
    homepage = "https://www.aquamaniac.de/rdm/projects/libchipcard";
    license = lib.licenses.lgpl21;
    maintainers = with lib.maintainers; [ aszlig ];
    platforms = lib.platforms.linux;
  };
}

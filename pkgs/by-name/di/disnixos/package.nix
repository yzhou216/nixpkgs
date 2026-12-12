{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  dysnomia,
  disnix,
  socat,
  pkg-config,
  getopt,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "disnixos";
  version = "0.9.4";

  src = fetchurl {
    url = "https://github.com/svanderburg/disnixos/releases/download/disnixos-${finalAttrs.version}/disnixos-${finalAttrs.version}.tar.gz";
    sha256 = "0adv6dm6hszjhzkfkw48pmi37zj32plcibk80r6bm907mm7n50lj";
  };

  strictDeps = true;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    bashNonInteractive # Shebangs of the installed scripts
    socat
    dysnomia
    disnix
    getopt
  ];

  configureFlags = [
    "ac_cv_path_socat=${lib.getExe socat}"
    "ac_cv_path_getopt=${lib.getExe getopt}"
    "ac_cv_path_dysnomia=${lib.getExe' dysnomia "dysnomia"}"
  ];

  meta = {
    description = "Provides complementary NixOS infrastructure deployment to Disnix";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
  };
})

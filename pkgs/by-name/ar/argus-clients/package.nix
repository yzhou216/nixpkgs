{
  lib,
  stdenv,
  fetchurl,
  libpcap,
  bison,
  flex,
  bashNonInteractive,
  cyrus_sasl,
  tcp_wrappers,
  pkg-config,
  perl,
  libtirpc,
  libnsl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "argus-clients";
  version = "3.0.8.3";

  src = fetchurl {
    url = "http://qosient.com/argus/src/argus-clients-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-uNTvi6zbrYHAivQMPkhlNCoqRW9GOkgKvCf3mInds80=";
  };

  env.NIX_CFLAGS_COMPILE = toString [ "-I${libtirpc.dev}/include/tirpc" ];

  postPatch = ''
    for file in ./examples/*/*.pl; do
      substituteInPlace $file \
        --subst-var-by PERLBIN ${perl}/bin/perl
    done
  '';

  configureFlags = [ "--with-perl=${perl}/bin/perl" ];

  strictDeps = true;

  nativeBuildInputs = [
    bison
    flex
    pkg-config
  ];
  buildInputs = [
    libpcap
    cyrus_sasl
    tcp_wrappers
    flex # libfl, checked by AC_PROG_LEX
    libnsl
    bashNonInteractive # Shebang of argusclientbug
  ];

  meta = {
    description = "Clients for ARGUS";
    longDescription = ''
      Clients for Audit Record Generation and
      Utilization System (ARGUS). The Argus Project is focused on developing all
      aspects of large scale network situtational awareness derived from
      network activity audit. Argus, itself, is next-generation network
      flow technology, processing packets, either on the wire or in
      captures, into advanced network flow data. The data, its models,
      formats, and attributes are designed to support Network
      Operations, Performance and Security Management. If you need to
      know what is going on in your network, right now or historically,
      you will find Argus a useful tool.
    '';
    homepage = "https://openargus.org";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})

{
  bashNonInteractive,
  lib,
  mkKdeDerivation,
  pkg-config,
  pam,
  libgcrypt,
  socat,
}:
mkKdeDerivation {
  pname = "kwallet-pam";

  postPatch = ''
    sed -i pam_kwallet_init -e "s|socat|${lib.getBin socat}/bin/socat|"
  '';

  extraNativeBuildInputs = [ pkg-config ];
  extraBuildInputs = [
    bashNonInteractive # Shebang of libexec/pam_kwallet_init
    pam
    libgcrypt
  ];
}

{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  autoreconfHook,
  libax25,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ax25-tools";
  version = "0.0.10-rc5";

  strictDeps = true;

  nativeBuildInputs = [ autoreconfHook ];

  buildInputs = [ libax25 ];

  # src from linux-ax25.in-berlin.de remote has been
  # unreliable, pointing to github mirror from the radiocatalog
  src = fetchFromGitHub {
    owner = "radiocatalog";
    repo = "ax25-tools";
    tag = "ax25-tools-${finalAttrs.version}";
    hash = "sha256-yoFflC3KU3cKQEENj4MF793TvUdf38C2Q9B7nMuLgMg=";
  };

  # Linux 7.1 removed the amateur radio drivers along with the UAPI headers
  # that hdlcutil (sethdlc, smmixer) needs to talk to the hdlcdrv and baycom
  # drivers, which older kernels and out-of-tree modules still provide.
  # Take the headers from Linux 7.0, the last release that had them.
  postPatch =
    let
      linuxUapiHeader =
        name: hash:
        fetchurl {
          inherit name hash;
          url = "https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/plain/include/uapi/linux/${name}?h=v7.0";
        };
    in
    ''
      mkdir hdlcutil/linux
      cp ${linuxUapiHeader "hdlcdrv.h" "sha256-e0vwupPGDOv7QKtzLug0Uzf00YELlVVMkw/sv5cQKcA="} hdlcutil/linux/hdlcdrv.h
      cp ${linuxUapiHeader "baycom.h" "sha256-VQuu5mmHzXluemgB2uvM9ruztnO3JZrdLz6DiYVBF5A="} hdlcutil/linux/baycom.h
    '';

  configureFlags = [
    "--sysconfdir=/etc"
    "--localstatedir=/var/lib"
  ];

  meta = {
    description = "Non-GUI tools used to configure an AX.25 enabled computer";
    homepage = "https://linux-ax25.in-berlin.de/wiki/Main_Page";
    license = lib.licenses.lgpl21Only;
    maintainers = with lib.maintainers; [ sarcasticadmin ];
    platforms = lib.platforms.linux;
  };
})

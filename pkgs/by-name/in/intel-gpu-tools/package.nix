{
  lib,
  stdenv,
  fetchFromGitLab,

  # build time
  bison,
  docbook_xsl,
  docutils,
  flex,
  gtk-doc,
  meson,
  ninja,
  peg,
  pkg-config,
  util-macros,

  # runtime
  alsa-lib,
  bashNonInteractive,
  cairo,
  curl,
  elfutils,
  glib,
  gsl,
  jansson,
  json_c,
  kmod,
  libdrm,
  liboping,
  libpciaccess,
  libunwind,
  libx11,
  libxext,
  libxml2,
  libxrandr,
  libxv,
  openssl,
  pciutils,
  procps,
  python3,
  udev,
  valgrind,
  xmlrpc_c,
  xorgproto,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "intel-gpu-tools";
  version = "2.6";

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "drm";
    repo = "igt-gpu-tools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bm6CF8XsonQaWgNK+dN2hHJQ+xug7IM1SmQHybkizGQ=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    bison
    docbook_xsl
    docutils
    flex
    gtk-doc
    meson
    ninja
    peg # leg
    pkg-config
    python3 # Runs codegen scripts
    util-macros
  ];

  buildInputs = [
    alsa-lib
    bashNonInteractive # Shebang of intel_gpu_abrt
    cairo
    curl
    elfutils
    glib
    gsl
    gtk-doc # Looked for with pkg-config
    jansson
    json_c
    kmod
    libdrm
    liboping
    libpciaccess
    libunwind
    libx11
    libxext
    libxml2 # Required by xmlrpc.pc
    libxrandr
    libxv
    openssl
    pciutils
    procps
    python3
    udev
    valgrind
    xmlrpc_c
    xorgproto
  ];

  preConfigure = ''
    patchShebangs docs lib man scripts tests
  '';

  hardeningDisable = [ "bindnow" ];

  meta = {
    changelog = "https://gitlab.freedesktop.org/drm/igt-gpu-tools/-/blob/v${finalAttrs.version}/NEWS";
    homepage = "https://drm.pages.freedesktop.org/igt-gpu-tools/";
    description = "Tools for development and testing of the Intel DRM driver";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "i686-linux"
    ];
    maintainers = with lib.maintainers; [
      pSub
      ilkecan
    ];
  };
})

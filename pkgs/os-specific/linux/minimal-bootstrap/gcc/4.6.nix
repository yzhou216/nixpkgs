{
  lib,
  buildPlatform,
  hostPlatform,
  fetchurl,
  bash,
  tinycc,
  binutils,
  gnumake,
  gnupatch,
  gnused,
  gnugrep,
  gawk,
  diffutils,
  findutils,
  gnutar,
  gzip,
}:
let
  pname = "gcc";
  version = "4.6.4";

  src = fetchurl {
    url = "mirror://gnu/gcc/gcc-${version}/gcc-core-${version}.tar.gz";
    sha256 = "173kdb188qg79pcz073cj9967rs2vzanyjdjyxy9v0xb0p5sad75";
  };

  ccSrc = fetchurl {
    url = "mirror://gnu/gcc/gcc-${version}/gcc-g++-${version}.tar.gz";
    sha256 = "1fqqk5zkmdg4vmqzdmip9i42q6b82i3f6yc0n86n9021cr7ms2k9";
  };

  gmpVersion = "4.3.2";
  gmp = fetchurl {
    url = "mirror://gnu/gmp/gmp-${gmpVersion}.tar.gz";
    sha256 = "15rwq54fi3s11izas6g985y9jklm3xprfsmym3v1g6xr84bavqvv";
  };

  mpfrVersion = "2.4.2";
  mpfr = fetchurl {
    url = "mirror://gnu/mpfr/mpfr-${mpfrVersion}.tar.gz";
    sha256 = "0dxn4904dra50xa22hi047lj8kkpr41d6vb9sd4grca880c7wv94";
  };

  mpcVersion = "1.0.3";
  mpc = fetchurl {
    url = "mirror://gnu/mpc/mpc-${mpcVersion}.tar.gz";
    sha256 = "1hzci2zrrd7v3g1jk35qindq05hbl0bhjcyyisq9z209xb3fqzb1";
  };

  patches =
    if hostPlatform.isRiscV64 then
      [
        # GCC 4.6 predates RISC-V.  This is Ekaitz Zarraga's backport of the
        # port, made for the full-source bootstrap of GNU Guix, as one diff
        # against the release that also carries no-system-headers.patch.
        # The 4.6 branch is closed, so it cannot go upstream.
        (fetchurl {
          url = "https://codeberg.org/guix/guix/raw/commit/5fc42861048f03df2dc61fd74f3dd231346eab1d/gnu/packages/patches/gcc-boot-4.6.4-riscv64-support.patch";
          hash = "sha256-XTc+f3iGenogMqJqhR5EiCUQxdOJAAUhNdl+a58wo2E=";
        })
        # With STARTFILE_PREFIX_SPEC set, the driver searches /lib64/lp64d,
        # /usr/lib64/lp64d, /lib and /usr/lib in place of its standard library
        # directories, which include its own lib directory, so g++ did not find
        # libstdc++.a.  Empty it, as the gcc package does for current GCC with
        # patches/13/no-sys-dirs-riscv.patch.  The 4.6 branch is closed.
        ./no-sys-dirs-riscv.patch
        # crtstuff.c put the registration of the EH frames into .init, which
        # nothing runs on RISC-V, so every exception that a program from
        # gcc46-cxx threw ended in std::terminate.  Use .init_array, as GCC
        # does from 4.7 on.  The 4.6 branch is closed.
        ./riscv-init-array.patch
        # GCC 4.6 put the EH table of a function built with -ffunction-sections,
        # as libstdc++ is, into .gcc_except_table.<function> outside the COMDAT
        # group of the function.  When ld dropped a duplicate inline function,
        # its table stayed behind and referred to the dropped code, which ld
        # rejects on RISC-V, where the assembler leaves label differences to
        # the linker, so gcc10 did not link with libstdc++.a.  Backport of the
        # change of GCC 4.8 that puts the table into the group.
        ./except-table-comdat.patch
      ]
    else
      [
        # Remove hardcoded NATIVE_SYSTEM_HEADER_DIR
        ./no-system-headers.patch
      ];

  # config.sub was generated with outdated autotools, which get confused by
  # 4-component target tuples
  fakeBuildPlatform = lib.strings.removeSuffix "-musl" buildPlatform.config;
  fakeHostPlatform = lib.strings.removeSuffix "-musl" hostPlatform.config;
in
bash.runCommand "${pname}-${version}"
  {
    inherit pname version;

    nativeBuildInputs = [
      tinycc.compiler
      binutils
      gnumake
      gnupatch
      gnused
      gnugrep
      gawk
      diffutils
      findutils
      gnutar
      gzip
    ];

    passthru.tests.get-version =
      result:
      bash.runCommand "${pname}-get-version-${version}" { } ''
        ${result}/bin/gcc --version
        mkdir $out
      '';

    meta = {
      description = "GNU Compiler Collection, version ${version}";
      homepage = "https://gcc.gnu.org";
      license = lib.licenses.gpl3Plus;
      teams = [ lib.teams.minimal-bootstrap ];
      platforms = lib.platforms.unix;
      mainProgram = "gcc";
    };
  }
  ''
    # Unpack
    tar xzf ${src}
    tar xzf ${ccSrc}
    tar xzf ${gmp}
    tar xzf ${mpfr}
    tar xzf ${mpc}
    cd gcc-${version}

    ln -s ../gmp-${gmpVersion} gmp
    ln -s ../mpfr-${mpfrVersion} mpfr
    ln -s ../mpc-${mpcVersion} mpc

    # Patch
    ${lib.concatMapStringsSep "\n" (f: "patch -Np1 -i ${f}") patches}
    ${lib.optionalString hostPlatform.isRiscV64 ''
      # The backport predates GCC's move from struct ucontext, which musl
      # lacks, to ucontext_t in the signal frame unwinders
      sed -i 's/struct ucontext uc;/ucontext_t uc;/' gcc/config/riscv/linux-unwind.h
    ''}

    # Configure
    export CC="tcc -B ${tinycc.libs}/lib"
    export CFLAGS="-O2"
    export C_INCLUDE_PATH="${tinycc.libs}/include:$(pwd)/mpfr/src"
    export CPLUS_INCLUDE_PATH="$C_INCLUDE_PATH"

    # Avoid "Link tests are not allowed after GCC_NO_EXECUTABLES"
    export lt_cv_shlibpath_overrides_runpath=yes
    export ac_cv_func_memcpy=yes
    export ac_cv_func_strerror=yes

    bash ./configure \
      --prefix=$out \
      --build=${fakeBuildPlatform} \
      --host=${fakeHostPlatform} \
      --with-native-system-header-dir=${tinycc.libs}/include \
      --with-build-sysroot=${tinycc.libs}/include \
      --enable-checking=release \
      --disable-bootstrap \
      --disable-decimal-float \
      --disable-dependency-tracking \
      --disable-libatomic \
      --disable-libcilkrts \
      --disable-libgomp \
      --disable-libitm \
      --disable-libmudflap \
      --disable-libquadmath \
      --disable-libsanitizer \
      --disable-libssp \
      --disable-libvtv \
      --disable-lto \
      --disable-lto-plugin \
      --disable-multilib \
      --disable-nls \
      --disable-plugin \
      --disable-threads \
      --enable-languages=c \
      --enable-static \
      --disable-shared \
      --enable-threads=single \
      --disable-libstdcxx-pch \
      --disable-build-with-cxx

    # Build
    make -j $NIX_BUILD_CORES

    # Install
    make -j $NIX_BUILD_CORES install-strip
  ''

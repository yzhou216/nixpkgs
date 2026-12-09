{
  lib,
  fetchurl,
  bash,
  tinycc,
  musl,
  gnupatch,
  gnutar,
  gzip,
  buildPlatform,
}:
let
  pname = "tinycc-musl";
  release = rec {
    version = "unstable-2025-12-03";
    rev = "cb41cbfe717e4c00d7bb70035cda5ee5f0ff9341";
    url = "https://github.com/tinycc/tinycc/archive/${rev}.tar.gz";
    hash = "sha256-c4H5RKqSVc1WDoGSxbAkEkbSyD7qVLjrMXECmS/h4rs=";
    dir = "tinycc-${rev}";
  };

  aarch64 = import ./aarch64.nix;

  source = if buildPlatform.isAarch64 then aarch64 else release;
  inherit (source) version;

  src = fetchurl {
    inherit (source) url hash;
  };

  releasePatches = ''
    replace --file i386-asm.c --output i386-asm.c --match-on "switch(size)" --replace-with "if (reg >= 8) { cstr_printf(add_str, \"%%r%d%c\", reg, (size == 1) ? 'b' : ((size == 2) ? 'w' : ((size == 4) ? 'd' : ' '))); return; } switch(size)"

    # If performing ptr + (-1) for example, the offset should be ptrdiff_t and not size_t
    replace --file tccgen.c --output tccgen.c --match-on "vpush_type_size(pointed_type(&vtop[-1].type), &align);" --replace-with "vpush_type_size(pointed_type(&vtop[-1].type), &align); if (!(vtop[-1].type.t & VT_UNSIGNED)) gen_cast_s(VT_PTRDIFF_T);"
  '';

  # Run-time support for 128-bit long double on AArch64
  libtcc1Extra = lib.optionalString buildPlatform.isAarch64 " lib-arm64.o";

  # RISC-V takes the software long double routines of lib-arm64.c in place of
  # libtcc1.c, as in TinyCC's lib/Makefile
  libtcc1Name = if buildPlatform.isRiscV64 then "lib-arm64" else "libtcc1";

  tccTarget =
    {
      aarch64-linux = "ARM64";
      i686-linux = "I386";
      x86_64-linux = "X86_64";
      riscv64-linux = "RISCV64";
    }
    .${buildPlatform.system};

  patches = [
    ./static-link.patch
  ]
  # Only on riscv64, since they would change the stdenv of i686-linux and
  # x86_64-linux
  ++ lib.optionals buildPlatform.isRiscV64 [
    # static-link.patch makes every link static, also that of a shared
    # object, which TinyCC for RISC-V then fails in fill_local_got_entries,
    # as when gawk builds its extensions.  Not for upstream, which links
    # dynamically by default.
    ./shared-dynamic.patch
    # On RISC-V, libtcc1.a does long double arithmetic in software and calls
    # memcpy and memmove, which a static link then lacks: a program that only
    # calls strtold fails to link, so configure finds no strtold.  Not
    # upstream yet.
    ./libc-after-libtcc1.patch
  ];

  meta = {
    description = "Small, fast, and embeddable C compiler and interpreter";
    homepage = "https://repo.or.cz/w/tinycc.git";
    license = lib.licenses.lgpl21Only;
    teams = [ lib.teams.minimal-bootstrap ];
    platforms = [
      "aarch64-linux"
      "i686-linux"
      "x86_64-linux"
      "riscv64-linux"
    ];
  };

  tinycc-musl =
    bash.runCommand "${pname}-${version}"
      {
        inherit pname version meta;

        nativeBuildInputs = [
          tinycc.compiler
          gnupatch
          gnutar
          gzip
        ];
      }
      ''
        # Unpack
        tar xzf ${src}
        cd ${source.dir}

        # Patch
        ${lib.concatMapStringsSep "\n" (f: "patch -Np0 -i ${f}") patches}
        ${
          (if buildPlatform.isAarch64 then aarch64.patches else releasePatches)
          + lib.optionalString buildPlatform.isRiscV64 (import ./riscv64-asm.nix)
        }
        # Configure
        touch config.h

        # Build
        # We first have to recompile using tcc-0.9.26 as tcc-0.9.27 is not self-hosting,
        # but when linked with musl it is.
        ln -s ${musl}/lib/libtcc1.a ./libtcc1.a

        tcc \
          -B ${tinycc.libs}/lib \
          -DC2STR \
          -o c2str \
          conftest.c
        ./c2str include/tccdefs.h tccdefs_.h

        tcc -v \
          -static \
          -o tcc-musl \
          -D TCC_TARGET_${tccTarget}=1 \
          -D CONFIG_TCCDIR=\"\" \
          -D CONFIG_TCC_CRTPREFIX=\"{B}\" \
          -D CONFIG_TCC_ELFINTERP=\"/musl/loader\" \
          -D CONFIG_TCC_LIBPATHS=\"{B}\" \
          -D CONFIG_TCC_SYSINCLUDEPATHS=\"${musl}/include\" \
          -D TCC_LIBGCC=\"libc.a\" \
          -D TCC_LIBTCC1=\"libtcc1.a\" \
          -D CONFIG_TCC_STATIC=1 \
          -D CONFIG_USE_LIBGCC=1 \
          -D TCC_VERSION=\"0.9.27\" \
          -D ONE_SOURCE=1 \
          -D TCC_MUSL=1 \
          -D CONFIG_TCC_PREDEFS=1 \
          -D CONFIG_TCC_SEMLOCK=0 \
          -D CONFIG_TCC_BACKTRACE=0 \
          -B . \
          -B ${tinycc.libs}/lib \
          tcc.c
        # libtcc1.a
        rm -f libtcc1.a
        tcc -c -D HAVE_CONFIG_H=1 lib/${libtcc1Name}.c
        ${lib.optionalString buildPlatform.isAarch64 "tcc -c -D HAVE_CONFIG_H=1 lib/lib-arm64.c\n"}tcc -ar cr libtcc1.a ${libtcc1Name}.o${libtcc1Extra}

        # Rebuild tcc-musl with itself
        ./tcc-musl \
          -v \
          -static \
          -o tcc-musl \
          -D TCC_TARGET_${tccTarget}=1 \
          -D CONFIG_TCCDIR=\"\" \
          -D CONFIG_TCC_CRTPREFIX=\"{B}\" \
          -D CONFIG_TCC_ELFINTERP=\"/musl/loader\" \
          -D CONFIG_TCC_LIBPATHS=\"{B}\" \
          -D CONFIG_TCC_SYSINCLUDEPATHS=\"${musl}/include\" \
          -D TCC_LIBGCC=\"libc.a\" \
          -D TCC_LIBTCC1=\"libtcc1.a\" \
          -D CONFIG_TCC_STATIC=1 \
          -D CONFIG_USE_LIBGCC=1 \
          -D TCC_VERSION=\"0.9.27\" \
          -D ONE_SOURCE=1 \
          -D TCC_MUSL=1 \
          -D CONFIG_TCC_PREDEFS=1 \
          -D CONFIG_TCC_SEMLOCK=0 \
          -D CONFIG_TCC_BACKTRACE=0 \
          -B . \
          -B ${musl}/lib \
          tcc.c
        # libtcc1.a
        rm -f libtcc1.a
        ./tcc-musl -c -D HAVE_CONFIG_H=1 lib/${libtcc1Name}.c
        ./tcc-musl -c -D HAVE_CONFIG_H=1 lib/alloca.S
        ${lib.optionalString buildPlatform.isAarch64 "./tcc-musl -c -D HAVE_CONFIG_H=1 lib/lib-arm64.c\n"}./tcc-musl -ar cr libtcc1.a ${libtcc1Name}.o alloca.o${libtcc1Extra}

        # Install
        install -D tcc-musl $out/bin/tcc
        install -Dm444 libtcc1.a $out/lib/libtcc1.a
      '';
in
{
  compiler = bash.runCommand "${pname}-${version}-compiler" {
    inherit pname version meta;
    passthru.tests.hello-world =
      result:
      bash.runCommand "${pname}-simple-program-${version}" { } ''
        cat <<EOF >> test.c
        #include <stdio.h>
        int main() {
          printf("Hello World!\n");
          return 0;
        }
        EOF
        ${result}/bin/tcc -v -static -B${musl}/lib -o test test.c
        ./test
        mkdir $out
      '';
    passthru.tinycc-musl = tinycc-musl;
  } "install -D ${tinycc-musl}/bin/tcc $out/bin/tcc";

  libs =
    bash.runCommand "${pname}-${version}-libs"
      {
        inherit pname version meta;
      }
      ''
        mkdir $out
        cp -r ${musl}/* $out
        chmod +w $out/lib/libtcc1.a
        cp ${tinycc-musl}/lib/libtcc1.a $out/lib/libtcc1.a
      '';
}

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

  # The same branch as in tinycc/mes.nix, whose assembler also covers the
  # assembly of musl
  aarch64 = rec {
    version = "unstable-2026-02-05";
    rev = "29ff4ffc77f99f7938e0388ea32b2c01ee083a1c";
    url = "https://codeberg.org/aleksi/tinycc/archive/${rev}.tar.gz";
    hash = "sha256-W+xvS8tumpNdICJI5A/T0z4NskAhpqvDt03RzUN2IXg=";
    dir = "tinycc";
  };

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

  # Pad code to an alignment with NOPs, see tinycc/mes.nix
  aarch64Patches = ''
    replace --file tccasm.c --output tccasm.c --match-on "int n, offset, v, size, tok1;" --replace-with "int n, offset, v, size, tok1 = 0;"
    replace --file tccasm.c --output tccasm.c --match-on "memset(ptr, v, size);" --replace-with "memset(ptr, v, size);
                if (tok1 == TOK_ASMDIR_align && v == 0 && (sec->sh_flags & SHF_EXECINSTR) && !(ind & 3))
                    for (offset = 0; offset + 4 <= size; offset += 4)
                        write32le(ptr + offset, 0xd503201f);"
  '';

  # Run-time support for 128-bit long double on AArch64
  libtcc1Extra = lib.optionalString buildPlatform.isAarch64 " lib-arm64.o";

  tccTarget =
    {
      aarch64-linux = "ARM64";
      i686-linux = "I386";
      x86_64-linux = "X86_64";
    }
    .${buildPlatform.system};

  patches = [
    ./static-link.patch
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
        ${if buildPlatform.isAarch64 then aarch64Patches else releasePatches}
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
        tcc -c -D HAVE_CONFIG_H=1 lib/libtcc1.c
        ${lib.optionalString buildPlatform.isAarch64 "tcc -c -D HAVE_CONFIG_H=1 lib/lib-arm64.c\n"}tcc -ar cr libtcc1.a libtcc1.o${libtcc1Extra}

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
        ./tcc-musl -c -D HAVE_CONFIG_H=1 lib/libtcc1.c
        ./tcc-musl -c -D HAVE_CONFIG_H=1 lib/alloca.S
        ${lib.optionalString buildPlatform.isAarch64 "./tcc-musl -c -D HAVE_CONFIG_H=1 lib/lib-arm64.c\n"}./tcc-musl -ar cr libtcc1.a libtcc1.o alloca.o${libtcc1Extra}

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

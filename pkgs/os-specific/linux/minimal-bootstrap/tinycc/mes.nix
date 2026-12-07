# Build steps adapted from https://github.com/fosslinux/live-bootstrap/blob/1bc4296091c51f53a5598050c8956d16e945b0f5/sysa/tcc-0.9.27/tcc-0.9.27.kaem
#
# SPDX-FileCopyrightText: 2021-22 fosslinux <fosslinux@aussies.space>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  lib,
  buildPlatform,
  fetchurl,
  callPackage,
  kaem,
  tinycc-bootstrappable,
}:
let
  inherit (callPackage ./common.nix { }) buildTinyccMes;

  release = rec {
    version = "unstable-2025-12-03";
    rev = "cb41cbfe717e4c00d7bb70035cda5ee5f0ff9341";
    url = "https://github.com/tinycc/tinycc/archive/${rev}.tar.gz";
    hash = "sha256-c4H5RKqSVc1WDoGSxbAkEkbSyD7qVLjrMXECmS/h4rs=";
    dir = "tinycc-${rev}";
  };

  # The assembler for AArch64 of upstream lacks instructions and register
  # names that the inline assembly of the Mes C library uses.  This branch by
  # Aleksi Hannula has an assembler that covers them, a run-time library for
  # AArch64 that does not need the C library, and both fixes patched in below.
  aarch64 = rec {
    version = "unstable-2026-02-05";
    rev = "29ff4ffc77f99f7938e0388ea32b2c01ee083a1c";
    url = "https://codeberg.org/aleksi/tinycc/archive/${rev}.tar.gz";
    hash = "sha256-W+xvS8tumpNdICJI5A/T0z4NskAhpqvDt03RzUN2IXg=";
    dir = "tinycc";
  };

  source = if buildPlatform.isAarch64 then aarch64 else release;
  inherit (source) version;

  tarball = fetchurl {
    inherit (source) url hash;
  };

  releasePatches = ''
    replace --file i386-asm.c --output i386-asm.c --match-on "switch(size)" --replace-with "if (reg >= 8) { cstr_printf(add_str, \"%%r%d%c\", reg, (size == 1) ? 'b' : ((size == 2) ? 'w' : ((size == 4) ? 'd' : ' '))); return; } switch(size)"

    # If performing ptr + (-1) for example, the offset should be ptrdiff_t and not size_t
    replace --file tccgen.c --output tccgen.c --match-on "vpush_type_size(pointed_type(&vtop[-1].type), &align);" --replace-with "vpush_type_size(pointed_type(&vtop[-1].type), &align); if (!(vtop[-1].type.t & VT_UNSIGNED)) gen_cast_s(VT_PTRDIFF_T);"
  '';

  # The assembler pads code to an alignment with zeros, which do not decode
  # to an instruction on AArch64, and musl falls through such padding.  Pad
  # code with NOPs instead, as GNU as and the assembler of upstream do.  Not
  # submitted to the branch yet.
  aarch64Patches = ''
    replace --file tccasm.c --output tccasm.c --match-on "int n, offset, v, size, tok1;" --replace-with "int n, offset, v, size, tok1 = 0;"
    replace --file tccasm.c --output tccasm.c --match-on "memset(ptr, v, size);" --replace-with "memset(ptr, v, size);
                if (tok1 == TOK_ASMDIR_align && v == 0 && (sec->sh_flags & SHF_EXECINSTR) && !(ind & 3))
                    for (offset = 0; offset + 4 <= size; offset += 4)
                        write32le(ptr + offset, 0xd503201f);"
  '';

  src =
    (kaem.runCommand "tinycc-${version}-source" { } ''
      ungz --file ${tarball} --output tinycc.tar
      mkdir -p ''${out}
      cd ''${out}
      untar --file ''${NIX_BUILD_TOP}/tinycc.tar

      # Patch
      cd ${source.dir}
      # Static link by default
      replace --file libtcc.c --output libtcc.c --match-on "s->ms_extensions = 1;" --replace-with "s->ms_extensions = 1; s->static_link = 1;"
      ${if buildPlatform.isAarch64 then aarch64Patches else releasePatches}'')
    + "/${source.dir}";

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

  config_h = builtins.toFile "config_tccdefs.h" ''
    "#include <mes/config.h>\n"
  '';
  tccdefs = kaem.runCommand "tccdefs-${version}" { } ''
    mkdir ''${out}
    ${tinycc-bootstrappable.compiler}/bin/tcc \
      -B ${tinycc-bootstrappable.libs}/lib \
      -DC2STR \
      -o c2str \
      ${src}/conftest.c
    ./c2str ${src}/include/tccdefs.h tccdefs_.h
    catm ''${out}/tccdefs_.h tccdefs_.h ${config_h}
  '';

  tinycc-mes-boot = buildTinyccMes {
    pname = "tinycc-mes-boot";
    inherit src version meta;
    prev = tinycc-bootstrappable;
    buildOptions = [
      "-D HAVE_BITFIELD=1"
      "-D HAVE_FLOAT=1"
      "-D HAVE_LONG_LONG=1"
      "-D HAVE_SETJMP=1"
      "-D CONFIG_TCC_PREDEFS=1"
      "-I ${tccdefs}"
      "-D CONFIG_TCC_SEMLOCK=0"
    ];
    libtccSources = [
      "${src}/lib/libtcc1.c"
      "${src}/lib/alloca.S"
    ]
    ++ lib.optional buildPlatform.isAarch64 "${src}/lib/lib-arm64.c";
    libtccObjects = [
      "libtcc1.o"
      "alloca.o"
    ]
    ++ lib.optional buildPlatform.isAarch64 "lib-arm64.o";
    libtccBuildOptions = [
      "-D HAVE_FLOAT=1"
      "-D HAVE_LONG_LONG=1"
      "-D CONFIG_TCC_PREDEFS=1"
      "-I ${tccdefs}"
      "-D CONFIG_TCC_SEMLOCK=0"
    ];
  };
in
buildTinyccMes {
  pname = "tinycc-mes";
  inherit src version meta;
  prev = tinycc-mes-boot;
  buildOptions = [
    "-std=c99"
    "-D HAVE_BITFIELD=1"
    "-D HAVE_FLOAT=1"
    "-D HAVE_LONG_LONG=1"
    "-D HAVE_SETJMP=1"
    "-D CONFIG_TCC_PREDEFS=1"
    "-I ${tccdefs}"
    "-D CONFIG_TCC_SEMLOCK=0"
  ];
  libtccSources = [
    "${src}/lib/libtcc1.c"
    "${src}/lib/alloca.S"
  ]
  ++ lib.optional buildPlatform.isAarch64 "${src}/lib/lib-arm64.c";
  libtccObjects = [
    "libtcc1.o"
    "alloca.o"
  ]
  ++ lib.optional buildPlatform.isAarch64 "lib-arm64.o";
  libtccBuildOptions = [
    "-D HAVE_FLOAT=1"
    "-D HAVE_LONG_LONG=1"
    "-D CONFIG_TCC_PREDEFS=1"
    "-I ${tccdefs}"
    "-D CONFIG_TCC_SEMLOCK=0"
  ];
}

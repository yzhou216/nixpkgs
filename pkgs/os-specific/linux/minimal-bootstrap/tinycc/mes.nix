# Build steps adapted from https://github.com/fosslinux/live-bootstrap/blob/1bc4296091c51f53a5598050c8956d16e945b0f5/sysa/tcc-0.9.27/tcc-0.9.27.kaem
#
# SPDX-FileCopyrightText: 2021-22 fosslinux <fosslinux@aussies.space>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  lib,
  fetchurl,
  callPackage,
  kaem,
  tinycc-bootstrappable,
  buildPlatform,
}:
let
  inherit (callPackage ./common.nix { }) buildTinyccMes;

  # Runtime support in libtcc1.a, a subset of what TinyCC's lib/Makefile puts
  # there.  RISC-V takes the software long double routines of lib-arm64.c in
  # place of libtcc1.c.
  libtccNames = (if buildPlatform.isRiscV64 then [ "lib-arm64.c" ] else [ "libtcc1.c" ]) ++ [
    "alloca.S"
  ];
  libtccSources = map (name: "${src}/lib/${name}") libtccNames;
  libtccObjects = map (name: "${lib.head (lib.splitString "." name)}.o") libtccNames;

  version = "unstable-2025-12-03";
  rev = "cb41cbfe717e4c00d7bb70035cda5ee5f0ff9341";

  tarball = fetchurl {
    url = "https://github.com/tinycc/tinycc/archive/${rev}.tar.gz";
    hash = "sha256-c4H5RKqSVc1WDoGSxbAkEkbSyD7qVLjrMXECmS/h4rs=";
  };
  src =
    (kaem.runCommand "tinycc-${version}-source" { } ''
      ungz --file ${tarball} --output tinycc.tar
      mkdir -p ''${out}
      cd ''${out}
      untar --file ''${NIX_BUILD_TOP}/tinycc.tar

      # Patch
      cd tinycc-${rev}
      # Static link by default
      replace --file libtcc.c --output libtcc.c --match-on "s->ms_extensions = 1;" --replace-with "s->ms_extensions = 1; s->static_link = 1;"
      replace --file i386-asm.c --output i386-asm.c --match-on "switch(size)" --replace-with "if (reg >= 8) { cstr_printf(add_str, \"%%r%d%c\", reg, (size == 1) ? 'b' : ((size == 2) ? 'w' : ((size == 4) ? 'd' : ' '))); return; } switch(size)"

      # If performing ptr + (-1) for example, the offset should be ptrdiff_t and not size_t
      replace --file tccgen.c --output tccgen.c --match-on "vpush_type_size(pointed_type(&vtop[-1].type), &align);" --replace-with "vpush_type_size(pointed_type(&vtop[-1].type), &align); if (!(vtop[-1].type.t & VT_UNSIGNED)) gen_cast_s(VT_PTRDIFF_T);"

      # Like GNU as, take an R-type instruction whose second source operand is an
      # immediate for its I-type form, as in "add sp,sp,-16" of musl's
      # src/ldso/riscv64/tlsdesc.s.  Not upstream yet.
      replace --file riscv64-asm.c --output riscv64-asm.c --match-on "parse_operands(s1, &ops[0], 3);" --replace-with "parse_operands(s1, &ops[0], 3);
          if (ops[2].type != OP_REG) {
              switch (token) {
              case TOK_ASM_add: token = TOK_ASM_addi; break;
              case TOK_ASM_addw: token = TOK_ASM_addiw; break;
              case TOK_ASM_and: token = TOK_ASM_andi; break;
              case TOK_ASM_or: token = TOK_ASM_ori; break;
              case TOK_ASM_xor: token = TOK_ASM_xori; break;
              case TOK_ASM_slt: token = TOK_ASM_slti; break;
              case TOK_ASM_sltu: token = TOK_ASM_sltiu; break;
              case TOK_ASM_sll: token = TOK_ASM_slli; break;
              case TOK_ASM_sllw: token = TOK_ASM_slliw; break;
              case TOK_ASM_srl: token = TOK_ASM_srli; break;
              case TOK_ASM_srlw: token = TOK_ASM_srliw; break;
              case TOK_ASM_sra: token = TOK_ASM_srai; break;
              case TOK_ASM_sraw: token = TOK_ASM_sraiw; break;
              }
          }"

      # Like GNU as, take fscsr and fsrm without a destination register, as in
      # "fscsr t1" of musl's src/fenv/riscv64/fenv.S.  Not upstream yet.
      replace --file riscv64-asm.c --output riscv64-asm.c --match-on "parse_operands(s1, &ops[0], 2);" --replace-with "parse_operand(s1, &ops[0]);
          if (tok == ',' || (token != TOK_ASM_fscsr && token != TOK_ASM_fsrm)) {
              skip(',');
              parse_operand(s1, &ops[1]);
          } else {
              ops[1] = ops[0];
              ops[0] = zero;
          }"

      # Like GNU as, link the return address in the call pseudo-instruction,
      # which TinyCC assembled as a jump that loses it, as in "call setjmp" of
      # musl's src/signal/riscv64/sigsetjmp.s.  Not upstream yet.
      replace --file riscv64-asm.c --output riscv64-asm.c --match-on "asm_emit_opcode(0x67 | (0 << 12) | ENCODE_RS1(1));" --replace-with "asm_emit_opcode(0x67 | (0 << 12) | ENCODE_RD(1) | ENCODE_RS1(1));"
    '')
    + "/tinycc-${rev}";

  meta = {
    description = "Small, fast, and embeddable C compiler and interpreter";
    homepage = "https://repo.or.cz/w/tinycc.git";
    license = lib.licenses.lgpl21Only;
    teams = [ lib.teams.minimal-bootstrap ];
    platforms = [
      "i686-linux"
      "x86_64-linux"
      "riscv64-linux"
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
    inherit libtccSources libtccObjects;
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
  inherit libtccSources libtccObjects;
  libtccBuildOptions = [
    "-D HAVE_FLOAT=1"
    "-D HAVE_LONG_LONG=1"
    "-D CONFIG_TCC_PREDEFS=1"
    "-I ${tccdefs}"
    "-D CONFIG_TCC_SEMLOCK=0"
  ];
}

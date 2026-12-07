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
  version = "unstable-2025-12-03";
  rev = "cb41cbfe717e4c00d7bb70035cda5ee5f0ff9341";

  src = fetchurl {
    url = "https://github.com/tinycc/tinycc/archive/${rev}.tar.gz";
    hash = "sha256-c4H5RKqSVc1WDoGSxbAkEkbSyD7qVLjrMXECmS/h4rs=";
  };

  tccTarget =
    {
      i686-linux = "I386";
      x86_64-linux = "X86_64";
      riscv64-linux = "RISCV64";
    }
    .${buildPlatform.system};

  # RISC-V takes the software long double routines of lib-arm64.c in place of
  # libtcc1.c, as in TinyCC's lib/Makefile
  libtcc1Name = if buildPlatform.isRiscV64 then "lib-arm64" else "libtcc1";

  patches = [
    ./static-link.patch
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
        cd tinycc-${rev}

        # Patch
        ${lib.concatMapStringsSep "\n" (f: "patch -Np0 -i ${f}") patches}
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
        tcc -ar cr libtcc1.a ${libtcc1Name}.o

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
        ./tcc-musl -ar cr libtcc1.a ${libtcc1Name}.o alloca.o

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

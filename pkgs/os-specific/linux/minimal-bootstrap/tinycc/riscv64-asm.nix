# Fixes for the RISC-V assembler of TinyCC, for tinycc/mes.nix and
# tinycc/musl.nix, applied with replace from mescc-tools-extra.  Each makes it
# take assembly of musl that GNU as takes.
''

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
''

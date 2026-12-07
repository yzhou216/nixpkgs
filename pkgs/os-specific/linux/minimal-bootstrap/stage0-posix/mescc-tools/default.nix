{
  lib,
  derivationWithMeta,
  hostPlatform,
  kaem-unwrapped,
  M1,
  M2,
  blood-elf-0,
  hex2,
  m2libc,
  src,
  version,
  platforms,
  m2libcArch,
  baseAddress,
}:

let
  endianFlag = if hostPlatform.isLittleEndian then "--little-endian" else "--big-endian";
  bloodFlag = if hostPlatform.is64bit then "--64" else " ";

  # We need a few tools from mescc-tools-extra to assemble the output folder
  buildMesccToolsExtraUtil =
    name:
    derivationWithMeta {
      pname = "mescc-tools-extra-${name}";
      builder = kaem-unwrapped;
      args = [
        "--verbose"
        "--strict"
        "--file"
        (builtins.toFile "build-${name}.kaem" ''
          ''${M2} --architecture ${m2libcArch} \
            -f ''${m2libc}/sys/types.h \
            -f ''${m2libc}/stddef.h \
            -f ''${m2libc}/sys/utsname.h \
            -f ''${m2libc}/${m2libcArch}/linux/fcntl.c \
            -f ''${m2libc}/fcntl.c \
            -f ''${m2libc}/${m2libcArch}/linux/unistd.c \
            -f ''${m2libc}/${m2libcArch}/linux/sys/stat.c \
            -f ''${m2libc}/ctype.c \
            -f ''${m2libc}/stdlib.c \
            -f ''${m2libc}/stdarg.h \
            -f ''${m2libc}/stdio.h \
            -f ''${m2libc}/stdio.c \
            -f ''${m2libc}/string.c \
            -f ''${m2libc}/bootstrappable.c \
            -f ''${src}/mescc-tools-extra/${name}.c \
            --debug \
            -o ${name}.M1

          ''${blood-elf-0} ${endianFlag} ${bloodFlag} -f ${name}.M1 -o ${name}-footer.M1

          ''${M1} --architecture ${m2libcArch} \
            ${endianFlag} \
            -f ''${m2libc}/${m2libcArch}/${m2libcArch}_defs.M1 \
            -f ''${m2libc}/${m2libcArch}/libc-full.M1 \
            -f ${name}.M1 \
            -f ${name}-footer.M1 \
            -o ${name}.hex2

          ''${hex2} --architecture ${m2libcArch} \
            ${endianFlag} \
            -f ''${m2libc}/${m2libcArch}/ELF-${m2libcArch}-debug.hex2 \
            -f ${name}.hex2 \
            --base-address ${baseAddress} \
            -o ''${out}
        '')
      ];
      inherit
        version
        M1
        M2
        blood-elf-0
        hex2
        m2libc
        src
        ;
    };
  mkdir = buildMesccToolsExtraUtil "mkdir";
  cp = buildMesccToolsExtraUtil "cp";
  chmod = buildMesccToolsExtraUtil "chmod";
  replace = buildMesccToolsExtraUtil "replace";

  # The AArch64 backend of MesCC encodes register and immediate fields as
  # words that hex2 merges into the instruction, as on RISC-V.  hex2 only
  # does that for RISC-V, so build one that also does it for AArch64.
  # M2-Planet does not use these word directives on AArch64, so it is not
  # affected.
  hex2-word = derivationWithMeta {
    pname = "hex2-word";
    builder = kaem-unwrapped;
    args = [
      "--verbose"
      "--strict"
      "--file"
      (builtins.toFile "build-hex2-word.kaem" ''
        ''${replace} \
          --file ''${src}/mescc-tools/hex2.c \
          --output ./hex2.c \
          --match-on "if((Architecture == RISCV32) || (Architecture == RISCV64))" \
          --replace-with "if((Architecture == AARM64) || (Architecture == RISCV32) || (Architecture == RISCV64))"

        ''${M2} --architecture ${m2libcArch} \
          -f ''${m2libc}/sys/types.h \
          -f ''${m2libc}/stddef.h \
          -f ''${m2libc}/sys/utsname.h \
          -f ''${m2libc}/${m2libcArch}/linux/unistd.c \
          -f ''${m2libc}/${m2libcArch}/linux/fcntl.c \
          -f ''${m2libc}/fcntl.c \
          -f ''${m2libc}/${m2libcArch}/linux/sys/stat.c \
          -f ''${m2libc}/ctype.c \
          -f ''${m2libc}/stdlib.c \
          -f ''${m2libc}/stdarg.h \
          -f ''${m2libc}/stdio.h \
          -f ''${m2libc}/stdio.c \
          -f ''${m2libc}/bootstrappable.c \
          -f ''${src}/mescc-tools/hex2.h \
          -f ''${src}/mescc-tools/hex2_linker.c \
          -f ''${src}/mescc-tools/hex2_word.c \
          -f ./hex2.c \
          --debug \
          -o hex2.M1

        ''${blood-elf-0} ${endianFlag} ${bloodFlag} -f hex2.M1 -o hex2-footer.M1

        ''${M1} --architecture ${m2libcArch} \
          ${endianFlag} \
          -f ''${m2libc}/${m2libcArch}/${m2libcArch}_defs.M1 \
          -f ''${m2libc}/${m2libcArch}/libc-full.M1 \
          -f hex2.M1 \
          -f hex2-footer.M1 \
          -o hex2.hex2

        ''${hex2} --architecture ${m2libcArch} \
          ${endianFlag} \
          -f ''${m2libc}/${m2libcArch}/ELF-${m2libcArch}-debug.hex2 \
          -f hex2.hex2 \
          --base-address ${baseAddress} \
          -o ''${out}
      '')
    ];
    inherit
      version
      M1
      M2
      blood-elf-0
      hex2
      m2libc
      replace
      src
      ;
  };
in
derivationWithMeta {
  pname = "mescc-tools";
  builder = kaem-unwrapped;
  args = [
    "--verbose"
    "--strict"
    "--file"
    ./build.kaem
  ];
  inherit
    version
    M1
    M2
    blood-elf-0
    mkdir
    cp
    chmod
    replace
    m2libc
    src
    m2libcArch
    baseAddress
    bloodFlag
    endianFlag
    ;
  # hex2 is also installed, and MesCC uses it on AArch64
  hex2 = if hostPlatform.isAarch64 then hex2-word else hex2;

  meta = {
    description = "Collection of tools written for use in bootstrapping";
    homepage = "https://github.com/oriansj/mescc-tools";
    license = lib.licenses.gpl3Plus;
    teams = [ lib.teams.minimal-bootstrap ];
    inherit platforms;
  };
}

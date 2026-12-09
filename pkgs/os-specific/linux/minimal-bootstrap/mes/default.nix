let
  sourcesJson = (builtins.fromJSON (builtins.readFile ./sources.json));
  inherit (builtins) split filter isString;
in

{
  lib,
  fetchurl,
  callPackage,
  kaem,
  mescc-tools,
  buildPlatform,
}:

# Maintenance note:
# Build steps have been adapted from build-aux/bootstrap.sh.in
# as well as the live-bootstrap project
# https://github.com/fosslinux/live-bootstrap/blob/737bf61a26152fb82510a2797f0d712de918aa78/sysa/mes-0.25/mes-0.25.kaem

let
  pname = "mes";
  version = "0.27.1";

  src = fetchurl {
    url = "mirror://gnu/mes/mes-${version}.tar.gz";
    hash = "sha256-GDpA6kfqSfih470bnRLmdjdNZNY7x557wa59Zz398l0=";
  };

  srcDir = "mes-${version}";

  # No release of GNU Mes supports AArch64 yet.  Upstream carries the port by
  # Aleksi Hannula on its wip-aarch64 branch, after many unrelated drafts.
  # Take the files that the port adds from there, and make its small changes
  # to existing files below.
  aarch64Port = rec {
    rev = "dc0fcdb4937e53561d18673692d41985224fcd8c";
    src = fetchurl {
      url = "https://codeberg.org/mes/mes/archive/${rev}.tar.gz";
      hash = "sha256-exPny/evHXHNjww53YYM3fDNmpT9sarw+e/D7Hx1lTs=";
    };
    directories = [
      "include/linux/aarch64"
      "lib/aarch64-mes"
      "lib/aarch64-mes-gcc"
      "lib/aarch64-mes-mescc"
      "lib/linux/aarch64-mes"
      "lib/linux/aarch64-mes-gcc"
      "lib/linux/aarch64-mes-m2"
      "lib/linux/aarch64-mes-mescc"
      "lib/m2/aarch64"
      "module/mescc/aarch64"
    ];
    files = [
      "include/linux/aarch64/kernel-stat.h"
      "include/linux/aarch64/signal.h"
      "include/linux/aarch64/syscall.h"
      "kaem.aarch64"
      "lib/aarch64-mes-gcc/setjmp.c"
      "lib/aarch64-mes-mescc/setjmp.c"
      "lib/aarch64-mes/aarch64.M1"
      "lib/linux/aarch64-mes-gcc/_exit.c"
      "lib/linux/aarch64-mes-gcc/_write.c"
      "lib/linux/aarch64-mes-gcc/crt1.c"
      "lib/linux/aarch64-mes-gcc/crti.c"
      "lib/linux/aarch64-mes-gcc/crtn.c"
      "lib/linux/aarch64-mes-gcc/exit-42.S"
      "lib/linux/aarch64-mes-gcc/hello-mes.S"
      "lib/linux/aarch64-mes-gcc/syscall-internal.c"
      "lib/linux/aarch64-mes-gcc/syscall.c"
      "lib/linux/aarch64-mes-m2/_exit.c"
      "lib/linux/aarch64-mes-m2/_write.c"
      "lib/linux/aarch64-mes-m2/crt1.M1"
      "lib/linux/aarch64-mes-m2/crt1.c"
      "lib/linux/aarch64-mes-m2/syscall.c"
      "lib/linux/aarch64-mes-mescc/_exit.c"
      "lib/linux/aarch64-mes-mescc/_write.c"
      "lib/linux/aarch64-mes-mescc/crt1.c"
      "lib/linux/aarch64-mes-mescc/syscall-internal.c"
      "lib/linux/aarch64-mes-mescc/syscall.c"
      "lib/linux/aarch64-mes/elf64-0exit-42.hex2"
      "lib/linux/aarch64-mes/elf64-0header.hex2"
      "lib/linux/aarch64-mes/elf64-body-exit-42.hex2"
      "lib/linux/aarch64-mes/elf64-body-hello-mes.hex2"
      "lib/linux/aarch64-mes/elf64-footer-single-main.hex2"
      "lib/linux/aarch64-mes/elf64-header.hex2"
      "lib/m2/aarch64/ELF-aarch64.hex2"
      "lib/m2/aarch64/aarch64_defs.M1"
      "module/mescc/aarch64/as.scm"
      "module/mescc/aarch64/info.scm"

    ];
  };

  nyacc = callPackage ./nyacc.nix { inherit nyacc; };

  intptr =
    {
      aarch64-linux = "long";
      i686-linux = "int";
      x86_64-linux = "long";
      riscv64-linux = "long";
    }
    .${buildPlatform.system};
  uintptr = "unsigned ${intptr}";

  config_h = builtins.toFile "config.h" ''
    #ifndef _MES_CONFIG_H
    #undef SYSTEM_LIBC
    #define MES_VERSION "${version}"
    #ifndef __M2__
    typedef ${uintptr} uintptr_t;
    typedef ${uintptr} size_t;
    typedef ${intptr} ssize_t;
    typedef ${intptr} intptr_t;
    typedef ${intptr} ptrdiff_t;
    #define __MES_SIZE_T
    #define __MES_SSIZE_T
    #define __MES_INTPTR_T
    #define __MES_UINTPTR_T
    #define __MES_PTRDIFF_T
    #endif
    #endif
  '';

  arch =
    {
      aarch64-linux = "aarch64";
      i686-linux = "x86";
      x86_64-linux = "x86_64";
      riscv64-linux = "riscv64";
    }
    .${buildPlatform.system};

  sources = sourcesJson."${arch}.linux.mescc";

  inherit (sources)
    libc_mini_SOURCES
    libmescc_SOURCES
    libc_SOURCES
    mes_SOURCES
    ;

  # add symlink() to libc+tcc so we can use it in ln-boot
  libc_tcc_SOURCES = "${sources.libc_tcc_SOURCES} lib/linux/symlink.c";
  setjmp_x86_64 = ./setjmp_x86_64.c;

  meta = {
    description = "Scheme interpreter and C compiler for bootstrapping";
    homepage = "https://www.gnu.org/software/mes";
    license = lib.licenses.gpl3Plus;
    teams = [ lib.teams.minimal-bootstrap ];
    platforms = [
      "aarch64-linux"
      "i686-linux"
      "x86_64-linux"
      "riscv64-linux"
    ];
  };

  # Fixes for bugs in the release
  releaseFixups = ''
    # rax is used to indicate the syscall; we need to inform the assembler that rax should not be used to
    # pass the exit code as it would be overwritten
    exit_c=lib/linux/x86_64-mes-gcc/_exit.c
    replace --file ''${exit_c} --output ''${exit_c} --match-on "(code)" --replace-with "(code) : \"rax\", \"rdi\""

    # Replace broken implementation of setjmp & longjmp with asm.
    cp ${setjmp_x86_64} lib/x86_64-mes-gcc/setjmp.c

    # wrong number of arguments for linkat() syscall
    link_c=lib/linux/link.c
    replace --file ''${link_c} --output ''${link_c} --match-on "_sys_call4" --replace-with "_sys_call5"
    replace --file ''${link_c} --output ''${link_c} --match-on "AT_FDCWD, (long) new_name" --replace-with "AT_FDCWD, (long) new_name, 0"

    # wrong syscall number used for nanosleep.
    amd64_syscall_h=include/linux/x86_64/syscall.h
    replace --file ''${amd64_syscall_h} --output ''${amd64_syscall_h} --match-on "SYS_nanosleep 0x33" --replace-with "SYS_nanosleep 0x23"

    # strpbrk should return NULL when there is no match.
    # The order of these `replace` commands is significant.
    strpbrk_c=lib/string/strpbrk.c
    replace --file ''${strpbrk_c} --output ''${strpbrk_c} --match-on "return p;" --replace-with "return 0;"
    replace --file ''${strpbrk_c} --output ''${strpbrk_c} --match-on "break;" --replace-with "return p;"

    # Wrong type used; fix.
    # ntoab.c:  __measbi_uldiv should use unsigned long as per "ul", not size_t
    # ioctl3.c: unsigned long used to align with ioctl.c
    # lib.h:    change ioctl3 signature, per above
    ntoab=lib/mes/ntoab.c
    replace --file ''${ntoab} --output ''${ntoab} --match-on "size_t" --replace-with "unsigned long"
    ioctl=lib/linux/ioctl3.c
    replace --file ''${ioctl} --output ''${ioctl} --match-on "size_t" --replace-with "unsigned long"
    lib_h=include/mes/lib.h
    replace --file ''${lib_h} --output ''${lib_h} --match-on "size_t command" --replace-with "unsigned long command"

    # vfprintf assumes %d arguments can be accessed as `long`. This
    # is true on sign-extending platforms like RV64, but not on i686 or x86_64.
    # Let's use the caller-specified width for better portability. Also account for
    # potential need to zero-extend.
    vfprintf_c=lib/stdio/vfprintf.c
    replace --file ''${vfprintf_c} --output ''${vfprintf_c} --match-on "int count = 0;" --replace-with "int count = 0; int has_l = 0;"
    replace --file ''${vfprintf_c} --output ''${vfprintf_c} --match-on "long d = va_arg (ap, long);" --replace-with "
      long d;
      if (has_l) {
        has_l = 0;
        d = va_arg (ap, long);
      } else if (c != 'd' && c != 'i') {
        d = (long) (va_arg (ap, unsigned int));
      } else {
        d = (long) (va_arg (ap, int));
      }
    "
    replace --file ''${vfprintf_c} --output ''${vfprintf_c} --match-on "if (c == 'l')" --replace-with "
      if (c == 'l') {
        /* this is annoying to patch... */
        has_l = 1;
        c = *++p;
      } else if (0)"
    # Also, get rid of va_arg8
    replace --file ''${vfprintf_c} --output ''${vfprintf_c} --match-on "va_arg8" --replace-with "va_arg"
    # Same thing for vsnprintf.
    vsnprintf_c=lib/stdio/vsnprintf.c
    replace --file ''${vsnprintf_c} --output ''${vsnprintf_c} --match-on "int count = 0;" --replace-with "int count = 0; int has_l = 0;"
    replace --file ''${vsnprintf_c} --output ''${vsnprintf_c} --match-on "long d = va_arg (ap, long);" --replace-with "
      long d;
      if (has_l) {
        has_l = 0;
        d = va_arg (ap, long);
      } else if (c != 'd' && c != 'i') {
        d = (long) (va_arg (ap, unsigned int));
      } else {
        d = (long) (va_arg (ap, int));
      }
    "
    replace --file ''${vsnprintf_c} --output ''${vsnprintf_c} --match-on "if (c == 'l')" --replace-with "
      if (c == 'l') {
        /* this is annoying to patch... */
        has_l = 1;
        c = *++p;
      } else if (0)"
    replace --file ''${vsnprintf_c} --output ''${vsnprintf_c} --match-on "va_arg8" --replace-with "va_arg"
  '';

  # Fix for a bug in the release that breaks mescc on riscv64.  Only there,
  # since it would change the stdenv of i686-linux and x86_64-linux.
  riscv64Fixups = ''
    # M2-Planet's int is 64 bits wide on 64-bit platforms, and the kernel
    # sets only the low 32 bits of the status.  So mes-m2 reads garbage
    # in the upper half, and on riscv64 mescc then takes the M1 and hex2
    # it runs for failures.  Backported from GNU Mes 0.27.2, commit
    # ecbc87b85779891649cd3186a568c3bdffdf93c4.
    wait4_c=lib/linux/wait4.c
    replace --file ''${wait4_c} --output ''${wait4_c} --match-on "return _sys_call4 (SYS_wait4," --replace-with "
    #if __M2__
      *long_status_ptr = 0;
    #endif
      return _sys_call4 (SYS_wait4,"
  '';

  # Add the AArch64 port.  These are the changes of commits 4327eb76 ("lib:
  # Add support for AArch64."), 8f7ce851 ("mes: Set arch correctly on
  # aarch64.") and 0c0a7431 ("mescc: Implement aarch64 support.") on
  # upstream's wip-aarch64 branch to existing files.
  aarch64Fixups = ''
    ungz --file ${aarch64Port.src} --output ''${NIX_BUILD_TOP}/aarch64-port.tar
    mkdir ''${NIX_BUILD_TOP}/aarch64-port
    cd ''${NIX_BUILD_TOP}/aarch64-port
    untar --non-strict --file ''${NIX_BUILD_TOP}/aarch64-port.tar
    cd ''${MES_PREFIX}
    ${lib.concatMapStringsSep "\n" (d: "mkdir -p ${d}") aarch64Port.directories}
    ${lib.concatMapStringsSep "\n" (
      f: "cp \${NIX_BUILD_TOP}/aarch64-port/mes/${f} ${f}"
    ) aarch64Port.files}

    fcntl_h=include/fcntl.h
    replace --file ''${fcntl_h} --output ''${fcntl_h} --match-on "#ifdef __arm__" --replace-with "#if __arm__ || __aarch64__"

    setjmp_h=include/setjmp.h
    replace --file ''${setjmp_h} --output ''${setjmp_h} --match-on "#elif __riscv && (__GNUC__ || __TINYC__)" --replace-with "#elif __aarch64__ && (__GNUC__ || __TINYC__)
    typedef struct
    {
      long __gprs[10]; /* Note: Keep in sync with lib/aarch64-mes-gcc/setjmp.c */
      long __fp;
      long __lr;
      long __sp;
      long __fprs[8]; /* Note: Keep in sync with lib/aarch64-mes-gcc/setjmp.c */
    } __jmp_buf;
    #elif __riscv && (__GNUC__ || __TINYC__)"

    stdint_h=include/stdint.h
    replace --file ''${stdint_h} --output ''${stdint_h} --match-on "#elif __x86_64__ || __riscv_xlen == 64" --replace-with "#elif __x86_64__ || __riscv_xlen == 64 || __aarch64__"

    # AArch64 has uname but not newuname
    uname_c=lib/linux/uname.c
    replace --file ''${uname_c} --output ''${uname_c} --match-on "  return _sys_call1 (SYS_newuname, long_uts);" --replace-with "#if defined (SYS_newuname)
      return _sys_call1 (SYS_newuname, long_uts);
    #else
      return _sys_call1 (SYS_uname, long_uts);
    #endif"

    mes_c=src/mes.c
    replace --file ''${mes_c} --output ''${mes_c} --match-on "  arch = \"riscv64\";" --replace-with "  arch = \"riscv64\";
    #elif __aarch64__
      arch = \"aarch64\";"

    mescc_scm=module/mescc/mescc.scm
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "  #:use-module (mescc armv4 info)" --replace-with "  #:use-module (mescc armv4 info)
      #:use-module (mescc aarch64 info)"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "(cond ((string-prefix? \"arm-mes-\" old-suffix) \".arm-mes-\")" --replace-with "(cond ((string-prefix? \"arm-mes-\" old-suffix) \".arm-mes-\")
                                   ((string-prefix? \"aarch64-mes-\" old-suffix) \".aarch64-mes-\")"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "((equal? arch \"arm\") (cond" --replace-with "((equal? arch \"aarch64\") (cond ((equal? machine \"64\") \"aarch64\")))
                          ((equal? arch \"arm\") (cond"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "(cond ((equal? arch \"arm\") (armv4-info))" --replace-with "(cond ((equal? arch \"arm\") (armv4-info))
              ((equal? arch \"aarch64\") (aarch64-info))"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "'(\"__arm__=1\"))" --replace-with "'(\"__arm__=1\"))
                      ((equal? arch \"aarch64\")
                       '(\"__aarch64__=1\"))"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "\"riscv64\" \"x86_64\")) \"64\")" --replace-with "\"riscv64\" \"x86_64\" \"aarch64\")) \"64\")"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "(cond ((equal? arch \"arm\") \"arm.M1\")" --replace-with "(cond ((equal? arch \"arm\") \"arm.M1\")
              ((equal? arch \"aarch64\") \"aarch64.M1\")"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "(cond ((equal? arch \"arm\") \"armv7l\")" --replace-with "(cond ((equal? arch \"arm\") \"armv7l\")
                    ((equal? arch \"aarch64\") \"aarch64\")"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "(string-suffix? \".arm-mes-E\" o)" --replace-with "(string-suffix? \".arm-mes-E\" o)
                        (string-suffix? \".aarch64-mes-E\" o)"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "(string-suffix? \".arm-mes-S\" o)" --replace-with "(string-suffix? \".arm-mes-S\" o)
                        (string-suffix? \".aarch64-mes-S\" o)"
    replace --file ''${mescc_scm} --output ''${mescc_scm} --match-on "(string-suffix? \".arm-mes-o\" o)" --replace-with "(string-suffix? \".arm-mes-o\" o)
                        (string-suffix? \".aarch64-mes-o\" o)"

    # Without the stat and lstat system calls, stat and lstat of the C
    # library call newfstatat with the flag of each other, so lstat follows
    # symbolic links and stat does not.  rm -f then leaves a dangling
    # symbolic link alone, and ln -s fails on it.  Not submitted upstream
    # yet.
    stat_c=lib/linux/stat.c
    replace --file ''${stat_c} --output ''${stat_c} --match-on "(long) statbuf, AT_SYMLINK_NOFOLLOW);" --replace-with "(long) statbuf, 0);"
    lstat_c=lib/linux/lstat.c
    replace --file ''${lstat_c} --output ''${lstat_c} --match-on "(long) statbuf, 0);" --replace-with "(long) statbuf, AT_SYMLINK_NOFOLLOW);"

    # The C library defines wchar_t as int, which conflicts with the
    # stddef.h of a compiler whose wchar_t is another type, such as the
    # unsigned int of GCC and TinyCC on AArch64.  Use the type of the
    # compiler when it gives one.  Not submitted upstream yet.
    types_h=include/sys/types.h
    replace --file ''${types_h} --output ''${types_h} --match-on "typedef int wchar_t;" --replace-with "#ifdef __WCHAR_TYPE__
    typedef __WCHAR_TYPE__ wchar_t;
    #else
    typedef int wchar_t;
    #endif"

    # MesCC never releases the register that holds the value of a switch
    # expression, so it stays allocated after the switch, also into the next
    # function.  AArch64 has few registers, so the leak quickly spills
    # registers to the stack, and the TinyCC of tinycc/bootstrappable.nix for
    # AArch64 returns early from its switch statements to avoid that.
    # Restore the registers of before the switch after it.  The fix applies
    # to every architecture, but it would change the stdenv of i686-linux and
    # x86_64-linux.  Not submitted upstream yet.
    compile_scm=module/mescc/compile.scm
    replace --file ''${compile_scm} --output ''${compile_scm} --match-on "(statements (flatten-cases statements))" --replace-with "(statements (flatten-cases statements))
                  (allocated (.allocated info))
                  (pushed (.pushed info))
                  (registers (.registers info))"
    replace --file ''${compile_scm} --output ''${compile_scm} --match-on "#:break (cdr (.break info)))))" --replace-with "#:break (cdr (.break info))
                    ;; Release the register of EXPR.
                    #:allocated allocated
                    #:pushed pushed
                    #:registers registers)))"
  '';

  srcPost =
    kaem.runCommand "${pname}-src-${version}"
      {
        outputs = [
          "out"
          "bin"
        ];
        inherit meta;
      }
      ''
        # Unpack source
        ungz --file ${src} --output mes.tar
        mkdir ''${out}
        cd ''${out}
        untar --non-strict --file ''${NIX_BUILD_TOP}/mes.tar # ignore symlinks

        MES_PREFIX=''${out}/${srcDir}

        cd ''${MES_PREFIX}

        cp ${config_h} include/mes/config.h

        ${releaseFixups}${lib.optionalString buildPlatform.isRiscV64 riscv64Fixups}${lib.optionalString buildPlatform.isAarch64 aarch64Fixups}
        mkdir include/arch
        cp include/linux/${arch}/kernel-stat.h include/arch/kernel-stat.h
        cp include/linux/${arch}/signal.h include/arch/signal.h
        cp include/linux/${arch}/syscall.h include/arch/syscall.h

        # Remove pregenerated files
        rm mes/module/mes/psyntax.pp mes/module/mes/psyntax.pp.header

        # These files are symlinked in the repo
        cp mes/module/srfi/srfi-9-struct.mes mes/module/srfi/srfi-9.mes
        cp mes/module/srfi/srfi-9/gnu-struct.mes mes/module/srfi/srfi-9/gnu.mes

        # Remove environment impurities
        __GUILE_LOAD_PATH="\"''${MES_PREFIX}/mes/module:''${MES_PREFIX}/module:${nyacc.guilePath}\""
        guile_module_scm=mes/module/mes/guile-module.mes
        guile_mes=mes/module/mes/guile.mes
        replace --file ''${guile_module_scm} --output ''${guile_module_scm} --match-on "(getenv \"GUILE_LOAD_PATH\")" --replace-with ''${__GUILE_LOAD_PATH}
        replace --file ''${guile_mes} --output ''${guile_mes} --match-on "(getenv \"GUILE_LOAD_PATH\")" --replace-with ''${__GUILE_LOAD_PATH}

        module_mescc_scm=module/mescc/mescc.scm
        replace --file ''${module_mescc_scm} --output ''${module_mescc_scm} --match-on "(getenv \"M1\")" --replace-with "\"${mescc-tools}/bin/M1\""
        replace --file ''${module_mescc_scm} --output ''${module_mescc_scm} --match-on "(getenv \"HEX2\")" --replace-with "\"${mescc-tools}/bin/hex2\""
        replace --file ''${module_mescc_scm} --output ''${module_mescc_scm} --match-on "(getenv \"BLOOD_ELF\")" --replace-with "\"${mescc-tools}/bin/blood-elf\""
        replace --file ''${module_mescc_scm} --output ''${module_mescc_scm} --match-on "(getenv \"srcdest\")" --replace-with "\"''${MES_PREFIX}\""

        mes_c=src/mes.c
        replace --file ''${mes_c} --output ''${mes_c} --match-on "getenv (\"MES_PREFIX\")" --replace-with "\"''${MES_PREFIX}\""
        replace --file ''${mes_c} --output ''${mes_c} --match-on "getenv (\"srcdest\")" --replace-with "\"''${MES_PREFIX}\""

        # Increase runtime resource limits
        gc_c=src/gc.c
        replace --file ''${gc_c} --output ''${gc_c} --match-on "getenv (\"MES_ARENA\")" --replace-with "\"100000000\""
        replace --file ''${gc_c} --output ''${gc_c} --match-on "getenv (\"MES_MAX_ARENA\")" --replace-with "\"100000000\""
        replace --file ''${gc_c} --output ''${gc_c} --match-on "getenv (\"MES_STACK\")" --replace-with "\"6000000\""

        # Create mescc.scm
        mescc_in=scripts/mescc.scm.in
        replace --file ''${mescc_in} --output ''${mescc_in} --match-on "(getenv \"MES_PREFIX\")" --replace-with "\"''${MES_PREFIX}\""
        replace --file ''${mescc_in} --output ''${mescc_in} --match-on "(getenv \"includedir\")" --replace-with "\"''${MES_PREFIX}/include\""
        replace --file ''${mescc_in} --output ''${mescc_in} --match-on "(getenv \"libdir\")" --replace-with "\"''${MES_PREFIX}/lib\""
        replace --file ''${mescc_in} --output ''${mescc_in} --match-on @prefix@ --replace-with ''${MES_PREFIX}
        replace --file ''${mescc_in} --output ''${mescc_in} --match-on @VERSION@ --replace-with ${version}
        replace --file ''${mescc_in} --output ''${mescc_in} --match-on @mes_cpu@ --replace-with ${arch}
        replace --file ''${mescc_in} --output ''${mescc_in} --match-on @mes_kernel@ --replace-with linux
        mkdir -p ''${bin}/bin
        cp ''${mescc_in} ''${bin}/bin/mescc.scm

        # Build mes-m2
        kaem --verbose --strict --file kaem.${arch}
        cp bin/mes-m2 ''${bin}/bin/mes-m2
        chmod 555 ''${bin}/bin/mes-m2
      '';

  srcPrefix = "${srcPost.out}/${srcDir}";

  cc = "${srcPost.bin}/bin/mes-m2";
  ccArgs = [
    "-e"
    "main"
    "${srcPost.bin}/bin/mescc.scm"
    "-D"
    "HAVE_CONFIG_H=1"
    "-I"
    "${srcPrefix}/include"
    "-I"
    "${srcPrefix}/include/linux/${arch}"
  ];

  CC = toString ([ cc ] ++ ccArgs);

  crt1 =
    kaem.runCommand "${pname}-crt1-${version}"
      {
        inherit meta;
      }
      ''
        mkdir ''${out}
        cd ''${out}
        ${CC} -c ${srcPrefix}/lib/linux/${arch}-mes-mescc/crt1.c
      '';

  mkLib =
    libname: sources:
    kaem.runCommand "${pname}-${libname}-${version}"
      {
        inherit meta;
      }
      ''
        cd ${srcPost}/${srcDir}
        LIBDIR=''${out}/lib
        mkdir -p ''${LIBDIR}
        catm ''${LIBDIR}/${libname}.c ${sources}

        ${CC} -S -o ''${LIBDIR}/${libname}.s ''${out}/lib/${libname}.c
        ${CC} -c -o ''${LIBDIR}/${libname}.a ''${LIBDIR}/${libname}.s
      '';

  libc-mini = mkLib "libc-mini" libc_mini_SOURCES;
  libmescc = mkLib "libmescc" libmescc_SOURCES;
  libc = mkLib "libc" libc_SOURCES;
  libc_tcc = mkLib "libc+tcc" libc_tcc_SOURCES;

  # Recompile Mes and Mes C library using mes-m2 bootstrapped Mes
  libs =
    kaem.runCommand "${pname}-m2-libs-${version}"
      {
        inherit pname version;

        passthru.tests.get-version =
          result:
          kaem.runCommand "${pname}-get-version-${version}" { } ''
            ${result}/bin/mes --version
            mkdir ''${out}
          '';

        inherit meta;
      }
      ''
        LIBDIR=''${out}/lib
        mkdir -p ''${out} ''${LIBDIR}

        mkdir -p ''${LIBDIR}/${arch}-mes

        # crt1.o
        cp ${crt1}/crt1.o ''${LIBDIR}/${arch}-mes
        cp ${crt1}/crt1.s ''${LIBDIR}/${arch}-mes

        # libc-mini.a
        cp ${libc-mini}/lib/libc-mini.a ''${LIBDIR}/${arch}-mes
        cp ${libc-mini}/lib/libc-mini.s ''${LIBDIR}/${arch}-mes

        # libmescc.a
        cp ${libmescc}/lib/libmescc.a ''${LIBDIR}/${arch}-mes
        cp ${libmescc}/lib/libmescc.s ''${LIBDIR}/${arch}-mes

        # libc.a
        cp ${libc}/lib/libc.a ''${LIBDIR}/${arch}-mes
        cp ${libc}/lib/libc.s ''${LIBDIR}/${arch}-mes

        # libc+tcc.a
        cp ${libc_tcc}/lib/libc+tcc.a ''${LIBDIR}/${arch}-mes
        cp ${libc_tcc}/lib/libc+tcc.s ''${LIBDIR}/${arch}-mes
      '';

  # Build mes itself
  compiler =
    let
      objs = filter isString (split " " mes_SOURCES);
      removeSrcPrefix = lib.removePrefix "src/";
    in
    kaem.runCommand "${pname}-${version}"
      {
        inherit pname version;

        passthru.tests.get-version =
          result:
          kaem.runCommand "${pname}-get-version-${version}" { } ''
            ${result}/bin/mes --version
            mkdir ''${out}
          '';

        inherit meta;
      }
      ''
        mkdir -p ''${out}/bin
        ${lib.concatMapStringsSep "\n" (obj: ''
          ${srcPost.bin}/bin/mes-m2 -e main ${srcPost.bin}/bin/mescc.scm -- \
            -D HAVE_CONFIG_H=1 \
            -I ${srcPrefix}/include \
            -I ${srcPrefix}/include/linux/${arch} \
            -I ${srcPost}/${srcDir}/src \
            -c \
            -o ${removeSrcPrefix obj}.o \
            ${srcPost}/${srcDir}/${obj}
        '') objs}

        ${srcPost.bin}/bin/mes-m2 -e main ${srcPost.bin}/bin/mescc.scm -- \
          -I ${srcPost}/${srcDir}/src \
          -L ''${srcPrefix}/lib \
          -L ${libs}/lib \
          -lc \
          -lmescc \
          -nostdlib \
          -o ''${out}/bin/mes \
          ${libs}/lib/${arch}-mes/crt1.o \
          ${lib.concatMapStringsSep " " (obj: "${removeSrcPrefix obj}.o") objs}
      '';
in
{
  inherit
    src
    srcPost
    srcPrefix
    nyacc
    ;
  inherit compiler libs;
}

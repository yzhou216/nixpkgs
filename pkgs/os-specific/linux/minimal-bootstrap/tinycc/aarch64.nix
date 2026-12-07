# Source of TinyCC for AArch64, for tinycc/mes.nix and tinycc/musl.nix.  The
# assembler for AArch64 of upstream lacks instructions and register names
# that the inline assembly of the Mes C library and musl uses.  This branch
# by Aleksi Hannula has an assembler that covers them, and a run-time
# library for the 128-bit long double of AArch64.
rec {
  version = "unstable-2026-02-05";
  rev = "29ff4ffc77f99f7938e0388ea32b2c01ee083a1c";
  url = "https://codeberg.org/aleksi/tinycc/archive/${rev}.tar.gz";
  hash = "sha256-W+xvS8tumpNdICJI5A/T0z4NskAhpqvDt03RzUN2IXg=";
  dir = "tinycc";

  # Fixes for the branch, applied with replace from mescc-tools-extra, which
  # is all that the stage that builds tinycc/mes.nix has.  None of them is
  # submitted to the branch yet.
  patches = ''
    # The assembler pads code to an alignment with zeros, which do not decode
    # to an instruction on AArch64, and musl falls through such padding.  Pad
    # code with NOPs instead, as GNU as and the assembler of upstream do.
    replace --file tccasm.c --output tccasm.c --match-on "int n, offset, v, size, tok1;" --replace-with "int n, offset, v, size, tok1 = 0;"
    replace --file tccasm.c --output tccasm.c --match-on "memset(ptr, v, size);" --replace-with "memset(ptr, v, size);
                if (tok1 == TOK_ASMDIR_align && v == 0 && (sec->sh_flags & SHF_EXECINSTR) && !(ind & 3))
                    for (offset = 0; offset + 4 <= size; offset += 4)
                        write32le(ptr + offset, 0xd503201f);"

    # The run-time library calls memset and memmove, which TinyCC emits for
    # aggregates, but a static link searches the C library before it, so
    # programs that need nothing else from the C library fail to link.
    # Search the C library again after it, as GCC links libgcc and libc as
    # a group.
    replace --file tccelf.c --output tccelf.c --match-on "tcc_add_support(s1, TCC_LIBTCC1);" --replace-with "tcc_add_support(s1, TCC_LIBTCC1);
            /* In a static link, libtcc1 may need members of libc that the
               program does not, such as the memset and memmove that TinyCC
               emits for aggregates, so search libc again */
            if (s1->static_link)
                tcc_add_library(s1, \"c\");"

    # wchar_t is unsigned int on AArch64, but TinyCC gives wide characters
    # and strings the type int, so WCHAR_MIN and WCHAR_MAX of musl, which
    # depend on the sign of L'\0', do not match the wchar_t of musl.
    replace --file tccgen.c --output tccgen.c --match-on "t = VT_SHORT|VT_UNSIGNED;" --replace-with "t = VT_SHORT|VT_UNSIGNED;
            goto push_tokc;
    #elif defined TCC_TARGET_ARM64 && TARGETOS_Linux
            /* wchar_t is unsigned int in the AAPCS64, and an unsigned type
               acts as uintmax_t in #if */
            t = pp_expr ? VT_LLONG|VT_UNSIGNED : VT_INT|VT_UNSIGNED;"
    replace --file tccgen.c --output tccgen.c --match-on "t = VT_SHORT | VT_UNSIGNED;" --replace-with "t = VT_SHORT | VT_UNSIGNED;
    #elif defined TCC_TARGET_ARM64 && TARGETOS_Linux
            t = VT_INT | VT_UNSIGNED;"
    replace --file include/tccdefs.h --output include/tccdefs.h --match-on "    #define __WINT_TYPE__ unsigned short" --replace-with "    #define __WINT_TYPE__ unsigned short
    #elif defined __linux__ && defined __aarch64__
        #define __WCHAR_TYPE__ unsigned int
        #define __WINT_TYPE__ unsigned int"
  '';
}

# Source of the first GCC, which TinyCC compiles.  Elsewhere this is GCC
# 4.6.4, which has no AArch64 backend.  That backend was developed for GCC
# 4.7, the last series that builds with a C compiler, on the branch
# vendors/ARM/aarch64-4.7-branch of the GCC repository, so AArch64 uses the
# final commit of that branch.
{
  lib,
  fetchurl,
  hostPlatform,
}:
if hostPlatform.isAarch64 then
  let
    rev = "9d2b63d100ae7c99ee8b128fb41086fd85c8f57d";

    # Release of the same series, for the generated files that the
    # repository lacks
    release = fetchurl {
      url = "mirror://gnu/gcc/gcc-4.7.4/gcc-4.7.4.tar.gz";
      hash = "sha256-3bqlg8XU5PCSi/Fdn2tsKDNJ4W7txHveceG4E/bzeBk=";
    };
  in
  {
    version = "4.7.4-unstable-2013-05-07";
    dir = "gcc-${rev}";
    tarballs = [
      (fetchurl {
        url = "https://github.com/gcc-mirror/gcc/archive/${rev}.tar.gz";
        hash = "sha256-i6BRucfi3o892X0Aks/9F8r+wuLi9w8ewXpslJcsj4A=";
      })
    ];
    prepare = ''
      # The scanner of gengtype is generated with flex, which this stage
      # does not have.  gcc/gengtype-lex.l is the same in GCC 4.7.4.  The tar
      # of this stage predates --strip-components.
      tar xzf ${release} gcc-4.7.4/gcc/gengtype-lex.c
      mv gcc-4.7.4/gcc/gengtype-lex.c gcc/
      rm -r gcc-4.7.4

      # GMP 4.3.2 and MPFR 2.4.2 predate AArch64, so their config.guess and
      # config.sub reject it.  Use those of GCC, which know it.
      cp config.guess config.sub gmp/
      cp config.guess config.sub mpfr/
    '';
  }
else
  let
    version = "4.6.4";
  in
  {
    inherit version;
    dir = "gcc-${version}";
    tarballs = [
      (fetchurl {
        url = "mirror://gnu/gcc/gcc-${version}/gcc-core-${version}.tar.gz";
        sha256 = "173kdb188qg79pcz073cj9967rs2vzanyjdjyxy9v0xb0p5sad75";
      })
      (fetchurl {
        url = "mirror://gnu/gcc/gcc-${version}/gcc-g++-${version}.tar.gz";
        sha256 = "1fqqk5zkmdg4vmqzdmip9i42q6b82i3f6yc0n86n9021cr7ms2k9";
      })
    ];
    prepare =
      lib.concatMapStringsSep "\n" (f: "patch -Np1 -i ${f}") (
        if hostPlatform.isRiscV64 then
          [
            # GCC 4.6 predates RISC-V.  This is Ekaitz Zarraga's backport of
            # the port, made for the full-source bootstrap of GNU Guix, as one
            # diff against the release that also carries no-system-headers.patch.
            # The 4.6 branch is closed, so it cannot go upstream.
            (fetchurl {
              url = "https://codeberg.org/guix/guix/raw/commit/5fc42861048f03df2dc61fd74f3dd231346eab1d/gnu/packages/patches/gcc-boot-4.6.4-riscv64-support.patch";
              hash = "sha256-XTc+f3iGenogMqJqhR5EiCUQxdOJAAUhNdl+a58wo2E=";
            })
            # With STARTFILE_PREFIX_SPEC set, the driver searches
            # /lib64/lp64d, /usr/lib64/lp64d, /lib and /usr/lib in place of its
            # standard library directories, which include its own lib
            # directory, so g++ did not find libstdc++.a.  Empty it, as the gcc
            # package does for current GCC with patches/13/no-sys-dirs-riscv.patch.
            # The 4.6 branch is closed.
            ./no-sys-dirs-riscv.patch
            # crtstuff.c put the registration of the EH frames into .init,
            # which nothing runs on RISC-V, so every exception that a program
            # from gcc4-cxx threw ended in std::terminate.  Use .init_array,
            # as GCC does from 4.7 on.  The 4.6 branch is closed.
            ./riscv-init-array.patch
            # GCC 4.6 put the EH table of a function built with
            # -ffunction-sections, as libstdc++ is, into
            # .gcc_except_table.<function> outside the COMDAT group of the
            # function.  When ld dropped a duplicate inline function, its table
            # stayed behind and referred to the dropped code, which ld rejects
            # on RISC-V, where the assembler leaves label differences to the
            # linker, so gcc10 did not link with libstdc++.a.  Backport of the
            # change of GCC 4.8 that puts the table into the group.
            ./except-table-comdat.patch
          ]
        else
          [
            # Remove hardcoded NATIVE_SYSTEM_HEADER_DIR
            ./no-system-headers.patch
          ]
      )
      + lib.optionalString hostPlatform.isRiscV64 ''

        # The backport predates GCC's move from struct ucontext, which musl
        # lacks, to ucontext_t in the signal frame unwinders
        sed -i 's/struct ucontext uc;/ucontext_t uc;/' gcc/config/riscv/linux-unwind.h
      '';
  }

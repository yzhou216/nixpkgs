{
  wrapCC,
  callPackage,
  gcc15Stdenv,
}:
# GCC 11 does not build as C++20, the default of GCC 16
wrapCC (callPackage ./unwrapped.nix { stdenv = gcc15Stdenv; })

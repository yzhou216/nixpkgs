# Toolchains for bootstrapping rustc from source instead of upstream's
# binaries.  mrustc builds rustc 1.90 (mrustc-bootstrap), and each release
# below builds with the one before it, as upstream builds each release with
# the previous one.  LLVM 21 is the only version that all of them support:
# 1.96 and later need at least LLVM 21, and 1.91 to 1.94 support at most 21.
{
  lib,
  callPackage,
  pkgsBuildBuild,
  pkgsBuildHost,
  pkgsBuildTarget,
  pkgsHostTarget,
  llvmPackages_21,
  mrustc-bootstrap,
  wrapRustc,
}:

let
  llvmSharedFor = pkgSet: pkgSet.llvmPackages_21.libllvm.override { enableSharedLibraries = true; };

  releases = [
    {
      version = "1.91.1";
      sha256 = "sha256-ONziBdOfYVcSYfBEQjehzp7+y5cOdg2OxNlXr1tEVyM=";
    }
    {
      version = "1.92.0";
      sha256 = "sha256-ng0sp1x+J1/cdYJVv0sDr7PWXRVDYCdGkHyTO2kBw7g=";
    }
    {
      version = "1.93.1";
      sha256 = "sha256-TCMKRLPZyfPO+VCUNxn4OABY0nyR/aXjapqUfvAT4B8=";
    }
    {
      version = "1.94.1";
      sha256 = "sha256-TBQqYl8S4833FsaK4Z9PYNmK0UgmJ7CFebFYOOla1RQ=";
    }
    {
      version = "1.95.0";
      sha256 = "sha256-6puCqD5GlnU3w1ac6db6FoEcBDqW5lE3bDSecCQcpRU=";
    }
    {
      version = "1.96.1";
      sha256 = "sha256-0Km1GYxBhoU4rhKvKAZBY1UdBtzOqxHvCxvJqm6Yt6c=";
    }
    {
      version = "1.97.1";
      sha256 = "sha256-YiwrQpxTy/3A3TpR0DVU6RzWPr7BkSwfVwlkDN/vGp0=";
    }
    {
      version = "1.98.1";
      sha256 = "sha256-3J+LkXsyRE1sesQ8wbQJAT06mmMzOLtgwUza4dFe5lo=";
    }
    {
      version = "1.99.1";
      sha256 = "sha256-21a7xk20kc7aa3iigRptEhxjkziQb9lE9yAonL0CJFw=";
    }
    {
      version = "1.100.0";
      sha256 = "sha256-6JBFSFYxFwQ8JKZ8SWcRm3ye0wSCGYgoPnaBEizuyYs=";
    }
  ];

  buildWith =
    bootstrap:
    { version, sha256 }:
    callPackage ./rustc.nix {
      inherit version sha256;
      inherit (bootstrap) rustc cargo;
      forBootstrap = true;
      enableRustcDev = false;
      fastCross = false;
      rustfmt = null;
      llvmShared = llvmSharedFor pkgsHostTarget;
      llvmSharedForBuild = llvmSharedFor pkgsBuildBuild;
      llvmSharedForHost = llvmSharedFor pkgsBuildHost;
      llvmSharedForTarget = llvmSharedFor pkgsBuildTarget;
      llvmPackages = llvmPackages_21;
    };

  # Builds each release with the toolchain of the one before it, wrapped as
  # ./bootstrap.nix wraps upstream's binaries.  Unwrapped, its setup hook would
  # set CARGO_HOME to the build directory, and generate-copyright would then
  # take the crates of the source tree for third-party ones.
  chain =
    bootstrap: releases:
    if releases == [ ] then
      [ ]
    else
      let
        toolchain = buildWith bootstrap (lib.head releases);
      in
      [ toolchain ]
      ++ chain {
        rustc = wrapRustc toolchain;
        cargo = toolchain;
      } (lib.tail releases);

  toolchains = chain {
    rustc = mrustc-bootstrap;
    cargo = mrustc-bootstrap;
  } releases;

  # For example rust_1_91 for rustc 1.91.1
  attrName =
    toolchain: "rust_" + lib.replaceStrings [ "." ] [ "_" ] (lib.versions.majorMinor toolchain.version);
in
lib.listToAttrs (map (toolchain: lib.nameValuePair (attrName toolchain) toolchain) toolchains)

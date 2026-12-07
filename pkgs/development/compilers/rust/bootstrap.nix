{
  lib,
  stdenv,
  fetchurl,
  callPackage,
  wrapRustc,
  rustBootstrapChain,
  version,
  hashes,
}:

let
  platform = stdenv.hostPlatform.rust.rustcTarget;

  # The same release built from source, see ./bootstrap-chain.nix.  mrustc
  # bootstraps only x86_64-unknown-linux-gnu so far.
  fromSource =
    rustBootstrapChain."rust_${lib.replaceStrings [ "." ] [ "_" ] (lib.versions.majorMinor version)}"
      or null;

  src = fetchurl {
    url = "https://static.rust-lang.org/dist/rust-${version}-${platform}.tar.gz";
    sha256 = hashes.${platform} or (throw "missing bootstrap url for platform ${platform}");
  };

in
if
  platform == "x86_64-unknown-linux-gnu" && fromSource != null && fromSource.version == version
then
  {
    rustc-unwrapped = fromSource;
    rustc = wrapRustc fromSource;
    cargo = fromSource;
  }
else
  callPackage ./binary.nix {
    inherit version src platform;
    versionType = "bootstrap";
  }

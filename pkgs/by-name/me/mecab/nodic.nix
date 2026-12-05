{
  stdenv,
  bashNonInteractive,
  fetchFromGitHub,
  libiconv,
}:

let
  mecab-base = import ./base.nix { inherit bashNonInteractive fetchFromGitHub libiconv; };
in
stdenv.mkDerivation (
  finalAttrs:
  (
    (mecab-base finalAttrs)
    // {
      pname = "mecab-nodic";
    }
  )
)

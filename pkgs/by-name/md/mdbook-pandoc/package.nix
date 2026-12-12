{
  lib,
  callPackage,
  fetchFromGitHub,
  stdenv,
  makeWrapper,
  pandoc,
  rustPlatform,
  texliveSmall,
}:

rustPlatform.buildRustPackage rec {
  pname = "mdbook-pandoc";
  version = "0.11.1";

  src = fetchFromGitHub {
    owner = "max-heller";
    repo = "mdbook-pandoc";
    tag = "v${version}";
    hash = "sha256-Br+rt8OrAvLIRKlNyKJd97wb0/ZlQoBRCfGU1haxNa4=";
  };

  cargoHash = "sha256-pzRwxIEWVAJxa6tmjvalD/lFyK86vAmv78nAhp6X104=";

  nativeBuildInputs = [ makeWrapper ];

  nativeCheckInputs = [
    pandoc
    # some tests require pdflatex
    texliveSmall
  ];

  checkFlags = [
    # Snapshots of pandoc's output, recorded with pandoc 3.7 and out of date
    # with newer releases; upstream re-recorded them for pandoc 3.14 in
    # https://github.com/max-heller/mdbook-pandoc/commit/a3cfec9f6e721a15bff82fd1161729f6ba01b14a
    "--skip=pandoc::tests::five_item_deep_list"
    "--skip=tests::alerts::alerts"
    "--skip=tests::footnotes::footnotes"
    "--skip=tests::tables::basic"
    "--skip=tests::tables::empty"
    "--skip=tests::tables::wide"
  ];

  passthru = {
    wrapper = callPackage ./wrapper.nix { };
  };

  meta = {
    homepage = "https://github.com/max-heller/mdbook-pandoc";
    description = "A mdbook backend powered by Pandoc";
    changelog = "https://github.com/max-heller/mdbook-pandoc/releases/tag/${src.tag}";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      astro
    ];
  };
}

{
  buildPgrxExtension,
  cargo-pgrx_0_20_1,
  fetchFromGitHub,
  fetchpatch,
  lib,
  nix-update-script,
  postgresql,
}:
buildPgrxExtension (finalAttrs: {
  inherit postgresql;
  cargo-pgrx = cargo-pgrx_0_20_1;

  pname = "pg_graphql";
  version = "1.6.3";

  src = fetchFromGitHub {
    owner = "supabase";
    repo = "pg_graphql";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fQJumk5P9C6NqyS2FmUFeOS24Rp89upyVUyyT87pPOg=";
  };

  cargoPatches = [
    # Update pgrx to 0.20.1 for PostgreSQL 19 support
    # https://github.com/supabase/pg_graphql/pull/667
    (fetchpatch {
      name = "pg_graphql-pgrx-0.20.1.patch";
      url = "https://github.com/supabase/pg_graphql/commit/40fb65a060b903824a5d775fb9809019f960f567.patch";
      includes = [
        "Cargo.toml"
        "Cargo.lock"
      ];
      hash = lib.fakeHash;
    })
  ];

  cargoHash = lib.fakeHash;

  # pgrx tests try to install the extension into postgresql nix store
  doCheck = false;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "GraphQL support for PostgreSQL";
    homepage = "https://supabase.github.io/pg_graphql";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ julm ];
  };
})

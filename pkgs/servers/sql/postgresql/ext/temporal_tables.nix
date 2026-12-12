{
  fetchFromGitHub,
  fetchpatch,
  lib,
  postgresql,
  postgresqlBuildExtension,
}:

postgresqlBuildExtension (finalAttrs: {
  pname = "temporal_tables";
  version = "1.2.2";

  src = fetchFromGitHub {
    owner = "arkhipov";
    repo = "temporal_tables";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7+DCSPAPhsokWDq/5IXNhd7jY6FfzxxUjlsg/VJeD3k=";
  };

  patches = [
    # Fix build with PostgreSQL 19
    # https://github.com/arkhipov/temporal_tables/pull/84
    (fetchpatch {
      name = "temporal_tables-pg19.patch";
      url = "https://github.com/arkhipov/temporal_tables/commit/584202e79ece58d46154904fd026837b54fe2d44.patch";
      hash = lib.fakeHash;
    })
  ];

  meta = {
    description = "Temporal Tables PostgreSQL Extension";
    homepage = "https://github.com/arkhipov/temporal_tables";
    maintainers = with lib.maintainers; [ ggpeti ];
    platforms = postgresql.meta.platforms;
    license = lib.licenses.bsd2;
  };
})

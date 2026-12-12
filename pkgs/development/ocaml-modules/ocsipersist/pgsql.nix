{
  buildDunePackage,
  ocsipersist,
  logs,
  pgocaml,
}:

buildDunePackage {
  pname = "ocsipersist-pgsql";
  inherit (ocsipersist) version src;
  __structuredAttrs = true;

  propagatedBuildInputs = [
    logs
    ocsipersist
    pgocaml
  ];

  meta = ocsipersist.meta // {
    description = "Persistent key/value storage for OCaml using PostgreSQL";
  };
}

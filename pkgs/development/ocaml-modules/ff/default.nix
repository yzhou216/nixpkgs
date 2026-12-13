{
  buildDunePackage,
  ff-pbt,
  ff-sig,
  zarith,
  alcotest,
}:

buildDunePackage {
  pname = "ff";
  inherit (ff-sig) version src;
  __structuredAttrs = true;

  duneVersion = "3";

  propagatedBuildInputs = [
    ff-sig
    zarith
  ];

  checkInputs = [
    alcotest
    ff-pbt
  ];

  doCheck = true;

  meta = ff-sig.meta // {
    description = "OCaml implementation of Finite Field operations";
  };
}

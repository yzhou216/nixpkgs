{
  buildDunePackage,
  mparser,
  re,
}:

buildDunePackage {
  pname = "mparser-re";
  inherit (mparser) src version;
  __structuredAttrs = true;

  propagatedBuildInputs = [
    mparser
    re
  ];

  meta = mparser.meta // {
    description = "MParser plugin: RE-based regular expressions";
  };
}

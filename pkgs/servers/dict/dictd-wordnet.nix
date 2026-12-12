{
  lib,
  stdenv,
  python3,
  wordnet,
  writeScript,
  libfaketime,
}:

stdenv.mkDerivation rec {
  version = "542";
  pname = "dict-db-wordnet";

  strictDeps = true;

  # python3 and faketime generate the dictd index at build time, the wordnet
  # data files are read through their store path
  nativeBuildInputs = [
    python3
    libfaketime
  ];

  buildInputs = [
    wordnet
  ];
  convert = ./wordnet_structures.py;

  builder = writeScript "builder.sh" ''
    . ${stdenv}/setup
    mkdir -p $out/share/dictd/
    cd $out/share/dictd

    for i in ${wordnet}/dict/data.*; do
      DATA="$DATA `echo $i | sed -e s,data,index,` $i";
    done

    source_date=$(date --utc --date=@$SOURCE_DATE_EPOCH "+%F %T")
    faketime -f "$source_date" python ${convert} $DATA
    echo en_US.UTF-8 > locale
  '';

  meta = {
    description = "Dictd-compatible version of WordNet";

    longDescription = ''
      WordNet® is a large lexical database of English. This package makes
      the wordnet data available to dictd and by extension for lookup with
      the dict command.
    '';

    homepage = "https://wordnet.princeton.edu/";

    maintainers = [ ];
    platforms = lib.platforms.all;
  };
}

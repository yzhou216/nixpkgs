{
  bashNonInteractive,
  faust,
  flac,
  lame,
  libmpg123,
  libogg,
  libopus,
  libsndfile,
  libvorbis,
}:

faust.wrapWithBuildEnv {

  baseName = "faust2sndfile";

  strictDeps = true;

  buildInputs = [
    bashNonInteractive # Shebang of faust2sndfile
  ];

  propagatedBuildInputs = [
    flac
    lame
    libmpg123
    libogg
    libopus
    libsndfile
    libvorbis
  ];

}

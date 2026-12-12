{
  bashNonInteractive,
  mkKdeDerivation,

  alsa-lib,
  libcanberra,
  libpulseaudio,
}:
mkKdeDerivation {
  pname = "kmix";

  extraBuildInputs = [
    bashNonInteractive # Shebang of bin/kmixremote
    alsa-lib
    libcanberra
    libpulseaudio
  ];
}

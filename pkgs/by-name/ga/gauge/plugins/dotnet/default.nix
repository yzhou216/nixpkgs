{
  lib,
  makeGaugePlugin,
  gauge-unwrapped,
  stdenv,
  bashNonInteractive,
}:

makeGaugePlugin {
  pname = "dotnet";
  data = lib.importJSON ./data.json;

  repo = "getgauge/gauge-dotnet";
  releasePrefix = "gauge-dotnet-";
  isCrossArch = true;

  strictDeps = true;

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    bashNonInteractive # Shebang of launcher.sh
  ];

  meta = {
    description = "Gauge plugin that lets you write tests in C#";
    homepage = "https://github.com/getgauge/gauge-dotnet/";
    license = lib.licenses.asl20;
    maintainers = [ ];
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    inherit (gauge-unwrapped.meta) platforms;
  };
}

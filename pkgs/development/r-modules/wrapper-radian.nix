{
  lib,
  runCommand,
  R,
  radian,
  makeBinaryWrapper,
  recommendedPackages,
  packages,
  wrapR ? false,
}:

runCommand (radian.name + "-wrapper")
  {
    preferLocalBuild = true;
    allowSubstitutes = false;

    __structuredAttrs = true;
    strictDeps = true;

    buildInputs = [
      radian
    ]
    ++ recommendedPackages
    ++ packages;

    nativeBuildInputs = [
      makeBinaryWrapper
      R # Setup hook that collects R_LIBS_SITE from buildInputs
    ];

    passthru = { inherit recommendedPackages; };

    meta = radian.meta // {
      # To prevent builds on hydra
      hydraPlatforms = [ ];
      # prefer wrapper over the package
      priority = (radian.meta.priority or lib.meta.defaultPriority) - 1;
    };
  }
  (
    ''
      makeWrapper "${radian}/bin/radian" "$out/bin/radian" \
        --prefix "R_LIBS_SITE" ":" "$R_LIBS_SITE"
    ''
    + lib.optionalString wrapR ''
      cd ${R}/bin
      for exe in *; do
        makeWrapper "${R}/bin/$exe" "$out/bin/$exe" \
          --prefix "R_LIBS_SITE" ":" "$R_LIBS_SITE"
      done
    ''
  )

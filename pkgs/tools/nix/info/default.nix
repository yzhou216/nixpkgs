{
  stdenv,
  lib,
  coreutils,
  findutils,
  gnugrep,
  darwin,
  bash,
  # Avoid having GHC in the build-time closure of all NixOS configurations
  doCheck ? false,
  shellcheck,
}:

stdenv.mkDerivation {
  name = "nix-info";
  src = ./info.sh;

  path = lib.makeBinPath (
    [
      coreutils
      findutils
      gnugrep
    ]
    ++ (lib.optionals stdenv.hostPlatform.isDarwin [ darwin.DarwinTools ])
  );
  is_darwin = lib.boolToYesNo stdenv.hostPlatform.isDarwin;

  sandboxtest = ./sandbox.nix;
  relaxedsandboxtest = ./relaxedsandbox.nix;
  multiusertest = ./multiuser.nix;

  unpackCmd = ''
    mkdir nix-info
    cp $src ./nix-info/nix-info
  '';

  buildPhase = ''
    substituteInPlace ./nix-info \
      --subst-var path \
      --subst-var is_darwin \
      --subst-var multiusertest \
      --subst-var sandboxtest \
      --subst-var relaxedsandboxtest
  '';

  inherit doCheck;
  strictDeps = true;
  __structuredAttrs = true;
  nativeCheckInputs = [ shellcheck ];
  buildInputs = [ bash ];

  checkPhase = ''
    shellcheck ./nix-info
  '';

  installPhase = ''
    mkdir -p $out/bin
    cp ./nix-info $out/bin/nix-info
  '';

  preferLocalBuild = true;

  meta = {
    platforms = lib.platforms.all;
    license = lib.licenses.mit;
  };
}

{
  stdenv,
  lib,
  perl,
  pandoc,
  fetchFromGitHub,
  xdotool,
  wmctrl,
  xprop,
  net-tools,
  bashNonInteractive,
}:

stdenv.mkDerivation rec {
  pname = "jumpapp";
  version = "1.2";

  src = fetchFromGitHub {
    owner = "mkropat";
    repo = "jumpapp";
    rev = "v${version}";
    sha256 = "sha256-9sh0+zpDxwqRGC1jUgGTDdSDRdAFsL12mQ/Opwh/UBc=";
  };

  makeFlags = [ "PREFIX=$(out)" ];
  strictDeps = true;
  nativeBuildInputs = [
    pandoc
    perl
  ];
  buildInputs = [
    bashNonInteractive # Shebangs of jumpapp and jumpappify-desktop-entry
    xdotool
    wmctrl
    xprop
    net-tools
    perl
  ];
  postFixup =
    let
      runtimePath = lib.makeBinPath (lib.remove bashNonInteractive buildInputs);
    in
    ''
      sed -i "2 i export PATH=${runtimePath}:\$PATH" $out/bin/jumpapp
      sed -i "2 i export PATH=${perl}/bin:\$PATH" $out/bin/jumpappify-desktop-entry
    '';

  meta = {
    homepage = "https://github.com/mkropat/jumpapp";
    description = "Run-or-raise application switcher for any X11 desktop";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.matklad ];
  };
}

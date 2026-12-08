{
  lib,
  stdenv,
  fetchFromGitHub,
  bashNonInteractive,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "26.06";
  pname = "intel-cmt-cat";

  src = fetchFromGitHub {
    owner = "intel";
    repo = "intel-cmt-cat";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-4rpmbQzxLD7FrtIzE+iE4G0sU7Dvz4rWs4MSlJqZcok=";
  };

  strictDeps = true;

  # Shebangs of bin/pqos-msr and bin/pqos-os
  buildInputs = [ bashNonInteractive ];

  enableParallelBuilding = true;

  makeFlags = [
    "PREFIX=$(out)"
    "NOLDCONFIG=y"
  ];

  meta = {
    description = "User space software for Intel(R) Resource Director Technology";
    homepage = "https://github.com/intel/intel-cmt-cat";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ arkivm ];
    platforms = [ "x86_64-linux" ];
  };
})

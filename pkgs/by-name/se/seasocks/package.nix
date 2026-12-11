{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  python3,
  zlib,
  catch2,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "seasocks";
  version = "1.4.6";

  src = fetchFromGitHub {
    owner = "mattgodbolt";
    repo = "seasocks";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-R1McxZm2qsUoggFGfL587g+8eQf7si56xVkR8B8nehQ=";
  };

  postPatch = ''
    cp ${catch2}/include/catch2/catch.hpp src/test/c/catch/catch2/catch.hpp
  '';

  strictDeps = true;
  nativeBuildInputs = [
    cmake
    python3
  ];
  buildInputs = [ zlib ];

  doCheck = true;

  meta = {
    homepage = "https://github.com/mattgodbolt/seasocks";
    description = "Tiny embeddable C++ HTTP and WebSocket server";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ fredeb ];
  };
})

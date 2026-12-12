{
  lib,
  buildKodiAddon,
  fetchFromGitHub,
  bashNonInteractive,
  dateutil,
  requests,
  routing,
  vfs-libarchive,
  archive_tool,
  youtube,
  infotagger,
}:

buildKodiAddon rec {
  pname = "iagl";
  namespace = "plugin.program.iagl";
  version = "3.0.9";

  src = fetchFromGitHub {
    owner = "zach-morris";
    repo = "plugin.program.iagl";
    rev = version;
    hash = "sha256-b8nO3D/xTnj/5UDshGlIJdiHd75VhIlkrGUi0vkZqG4=";
  };

  strictDeps = true;

  buildInputs = [
    bashNonInteractive # Shebangs of applaunch.sh and the other launcher scripts
  ];

  propagatedBuildInputs = [
    dateutil
    requests
    routing
    vfs-libarchive
    archive_tool
    youtube
    infotagger
  ];

  meta = {
    homepage = "https://github.com/zach-morris/plugin.program.iagl";
    description = "Launch Games from the Internet using Kodi";
    license = lib.licenses.gpl3Plus;
    teams = [ lib.teams.kodi ];
  };
}

{
  lib,
  desktop-file-utils,
  fetchFromGitLab,
  gobject-introspection,
  gsound,
  gtk4,
  libadwaita,
  meson,
  ninja,
  nix-update-script,
  pkg-config,
  python3,
  stdenv,
  wrapGAppsHook4,
}:

let
  pythonEnv = python3.withPackages (
    ps: with ps; [
      pygobject3
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "chess-clock";
  version = "0.6.2";

  src = fetchFromGitLab {
    domain = "gitlab.gnome.org";
    owner = "World";
    repo = "chess-clock";
    rev = "v${finalAttrs.version}";
    hash = "sha256-jqWZI37ewkPmY+37dwJUJnBZcsBO1sn04r2qp8PIWTs=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    desktop-file-utils
    gobject-introspection
    meson
    ninja
    pkg-config
    pythonEnv # Shebang of chess-clock from python.find_installation
    wrapGAppsHook4
  ];

  buildInputs = [
    gsound
    gtk4
    libadwaita
    pythonEnv
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Time games of over-the-board chess";
    homepage = "https://gitlab.gnome.org/World/chess-clock";
    license = lib.licenses.gpl3Plus;
    mainProgram = "chess-clock";
    teams = [ lib.teams.gnome-circle ];
  };
})

{
  lib,
  stdenv,
  fetchFromCodeberg,
  fetchYarnDeps,
  yarnConfigHook,
  yarnBuildHook,
  yarnInstallHook,
  nodejs,
  nix-update-script,
  bashNonInteractive,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "keyoxide-cli";
  version = "0.4.4";

  src = fetchFromCodeberg {
    owner = "keyoxide";
    repo = "keyoxide-cli";
    tag = finalAttrs.version;
    hash = "sha256-lQEvtqFq3OBlXdYdrhMsAns4kimR2RfRx3VFNy4nEu8=";
  };

  yarnOfflineCache = fetchYarnDeps {
    inherit (finalAttrs) src;
    hash = "sha256-UxP5NkmA3MsrXhoa+JviDdW19HKE6Xpj1dkN7h0ggck=";
  };

  yarnBuildScript = "prettier";
  yarnBuildFlags = "src/commands.js";

  strictDeps = true;

  nativeBuildInputs = [
    yarnConfigHook
    yarnBuildHook
    yarnInstallHook
    # Needed for executing package.json scripts
    nodejs
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of the vendored chokidar-2, doipjs and ltx scripts
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://codeberg.org/keyoxide/keyoxide-cli/releases/tag/${finalAttrs.version}";
    description = "Command-line interface to locally verify decentralized identities";
    homepage = "https://codeberg.org/keyoxide/keyoxide-cli";
    license = lib.licenses.agpl3Plus;
    maintainers = [ ];
    mainProgram = "keyoxide";
  };
})

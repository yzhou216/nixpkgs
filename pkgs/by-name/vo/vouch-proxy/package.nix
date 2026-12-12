{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "vouch-proxy";
  version = "0.51.0";

  src = fetchFromGitHub {
    owner = "vouch";
    repo = "vouch-proxy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kmGsbhaqHLw04kyZjXYtlnKtzUF01H/vVt1MLqhghms=";
  };

  vendorHash = "sha256-aiwIByM619Ps/xNAVeOsII9XKzMguMF3Pi3phgPtneQ=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  preCheck = ''
    export VOUCH_ROOT=$PWD
  '';

  checkFlags =
    let
      skippedTests = [
        # requires network access to validate HMAC signatures
        "TestClaimsHMAC"
        # benchmark requiring a 95th percentile latency under 1 ms, which
        # fails on busy builders
        "TestValidateRequestHandlerPerf"
      ];
    in
    [ "-skip=^${lib.concatStringsSep "$|^" skippedTests}$" ];

  meta = {
    homepage = "https://github.com/vouch/vouch-proxy";
    description = "SSO and OAuth / OIDC login solution for NGINX using the auth_request module";
    changelog = "https://github.com/vouch/vouch-proxy/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      leona
      erictapen
    ];
    platforms = lib.platforms.linux;
    mainProgram = "vouch-proxy";
  };
})

{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  memcached,
  psutil,
  pylibmc,
  pytest,
  pytestCheckHook,
  requests,
  setuptools-scm,
  toml,
  xvfb,
  zc-lockfile,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytest-services";
  version = "2.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytest-dev";
    repo = "pytest-services";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6FyyotxVkGijtxt9//6iivWfdcU0xOMmbuyTlbgflgo=";
  };

  build-system = [
    setuptools-scm
    toml
  ];

  buildInputs = [ pytest ];

  dependencies = [
    requests
    psutil
    zc-lockfile
  ];

  optional-dependencies = {
    memcached = [ pylibmc ];
  };

  nativeCheckInputs = [
    memcached
    pytestCheckHook
    xvfb
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pythonImportsCheck = [ "pytest_services" ];

  # The lock_dir fixture keeps its lock files in /tmp/service-locks, which
  # Darwin builds share, so a lock file another build user left there fails
  # test_display_getter and test_xvfb with a PermissionError.  Give the tests a
  # lock directory of their own.
  preCheck = ''
    cat >>tests/conftest.py <<'EOF'


    @pytest.fixture(scope="session")
    def lock_dir(tmp_path_factory):
        return str(tmp_path_factory.mktemp("service-locks"))
    EOF
  '';

  disabledTests = [
    # Tests require binaries and additional parts
    "test_mysql"
  ];

  # Tests use sockets
  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Services plugin for pytest testing framework";
    homepage = "https://github.com/pytest-dev/pytest-services";
    changelog = "https://github.com/pytest-dev/pytest-services/blob/${finalAttrs.src.tag}/CHANGES.rst";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})

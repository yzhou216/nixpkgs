{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  pytest-base-url,
  pytest-html,
  pytest-mock,
  pytest-variables,
  pytest-xdist,
  pytest,
  pytestCheckHook,
  requests,
  selenium,
  tenacity,
}:

buildPythonPackage rec {
  pname = "pytest-selenium";
  version = "4.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pytest-dev";
    repo = "pytest-selenium";
    tag = version;
    hash = "sha256-fIyos73haqTAgp5WVvMwJswQAtXnsnUeXKjPweXLGRM=";
  };

  # pytester's inline runs drop the modules they imported, but the http
  # package keeps its stale "cookiejar" attribute, so the next run's requests
  # (>= 2.34) mixes two copies of http.cookiejar and fails with "You can only
  # merge into CookieJar".  Importing requests up front keeps a single copy.
  postPatch = ''
    echo "import requests  # noqa: F401" >> testing/conftest.py
  '';

  build-system = [
    hatch-vcs
    hatchling
  ];

  buildInput = [ pytest ];

  dependencies = [
    pytest-base-url
    pytest-html
    pytest-variables
    requests
    selenium
    tenacity
  ];

  nativeCheckInputs = [
    pytest-mock
    pytest-xdist
    pytestCheckHook
  ];

  pythonImportsCheck = [ "pytest_selenium" ];

  disabledTests = [
    # Tests require additional setup and/or network features
    "test_driver_quit"
    "test_driver_retry_pass"
    "test_event_listening_webdriver"
    "test_invalid_credentials_env"
    "test_invalid_credentials_file"
    "test_invalid_host"
    "test_launch_case_insensitive"
    "test_launch"
    "test_options"
    "test_preferences_marker"
    "test_profile"
    "test_xdist"
  ];

  meta = {
    description = "Plugin for running Selenium with pytest";
    homepage = "https://github.com/pytest-dev/pytest-selenium";
    changelog = "https://github.com/pytest-dev/pytest-selenium/releases/tag/${version}";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ fab ];
  };
}

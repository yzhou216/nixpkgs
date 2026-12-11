{
  mkKdeDerivation,
  sources,
  bashNonInteractive,
  pkg-config,
  rustPlatform,
  cargo,
  rustc,
  discount,
  corrosion,
  alpaka,
}:
mkKdeDerivation rec {
  pname = "kdepim-addons";

  inherit (sources.${pname}) version;

  cargoRoot = "plugins/webengineurlinterceptor/adblock";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version cargoRoot;
    src = sources.${pname};
    hash = "sha256-t62ThhOFWIqk+tgq+0ERSni2at+c1/9VHG88if6xG7A=";
  };

  extraNativeBuildInputs = [
    pkg-config
    rustPlatform.cargoSetupHook
    cargo
    rustc
  ];

  extraBuildInputs = [
    bashNonInteractive # Shebangs of bin/kmail_antivir.sh, bin/kmail_clamav.sh, bin/kmail_fprot.sh and bin/kmail_sav.sh
    discount
    corrosion
    alpaka
  ];
}

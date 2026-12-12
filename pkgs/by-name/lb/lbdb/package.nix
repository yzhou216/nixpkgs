{
  lib,
  stdenv,
  fetchurl,
  perl,
  bsd-finger,
  withAbook ? true,
  abook,
  withGnupg ? true,
  gnupg,
  withGoobook ? true,
  goobook,
  withKhard ? true,
  khard,
  withMu ? true,
  mu,
}:

let
  perl' = perl.withPackages (
    p: with p; [
      AuthenSASL
      ConvertASN1
      IOSocketSSL
      perlldap
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "lbdb";
  version = "0.57";

  src = fetchurl {
    url = "https://www.spinnaker.de/lbdb/download/lbdb-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-IS/i5A317T5Ulrxegh5LBoOmyVI7iIXn6HtjS8+SOog=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    perl # pod2man
  ];

  buildInputs = [
    perl'
  ]
  ++ lib.optional (!stdenv.hostPlatform.isDarwin) bsd-finger
  ++ lib.optional withAbook abook
  ++ lib.optional withGnupg gnupg
  ++ lib.optional withGoobook goobook
  ++ lib.optional withKhard khard
  ++ lib.optional withMu mu;

  configureFlags = [
    "PERL=${lib.getExe perl'}"
  ]
  ++ lib.optional (!stdenv.hostPlatform.isDarwin) "--with-finger=${lib.getExe' bsd-finger "finger"}"
  ++ lib.optional withAbook "--with-abook=${lib.getExe abook}"
  ++ lib.optional withGnupg "--with-gpg=${lib.getExe' gnupg "gpg"}"
  ++ lib.optional withGoobook "--with-goobook=${lib.getExe goobook}"
  ++ lib.optional withKhard "--with-khard=${lib.getExe khard}"
  ++ lib.optional withMu "--with-mu=${lib.getExe mu}";

  patches = [
    ./add-methods-to-rc.patch
  ];

  meta = {
    homepage = "https://www.spinnaker.de/lbdb/";
    description = "Little Brother's Database";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      kaiha
      bfortz
    ];
    platforms = lib.platforms.all;
  };
})

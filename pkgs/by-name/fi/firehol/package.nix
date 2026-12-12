{
  stdenv,
  lib,
  fetchFromGitHub,
  autoconf,
  automake,
  bashNonInteractive,
  curl,
  iprange,
  iproute2,
  iptables,
  iputils,
  kmod,
  net-tools,
  procps,
  tcpdump,
  traceroute,
  util-linux,
  whois,

  # If true, just install FireQOS without FireHOL
  onlyQOS ? false,
}:

stdenv.mkDerivation rec {
  pname = "firehol";
  version = "3.1.8";

  src = fetchFromGitHub {
    owner = "firehol";
    repo = "firehol";
    rev = "v${version}";
    sha256 = "sha256-6O3AoQs7Qzcin8VXQgJfCVsNOI74H6fE1DgqdY+e4bA=";
  };

  patches = [
    # configure tries to determine if `ping6` or the newer, combined
    # `ping` is installed by using `ping -6` which would fail.
    ./firehol-ping6.patch

    # put firehol config files in /etc/firehol (not $out/etc/firehol)
    # to avoid error on startup, see #35114
    ./firehol-sysconfdir.patch

    # we must quote "$UNAME_CMD", or the dash in
    # /nix/store/...-coreutils-.../bin/uname will be interpreted as
    # IFS -> error. this might be considered an upstream bug but only
    # appears when there are dashes in the command path
    ./firehol-uname-command.patch
  ];

  strictDeps = true;

  nativeBuildInputs = [
    autoconf
    automake
  ];
  buildInputs = [
    bashNonInteractive # Shebangs of installed scripts
    curl
    iprange
    iproute2
    iptables
    iputils
    kmod
    net-tools
    procps
    tcpdump
    traceroute
    util-linux
    whois
  ];

  preConfigure = "./autogen.sh";
  configureFlags = [
    "--localstatedir=/var"
    "--disable-doc"
    "--disable-man"
    "--disable-update-ipsets"
    # Runtime tools, which configure otherwise looks up in PATH
    "BRIDGE=${lib.getExe' iproute2 "bridge"}"
    "FLOCK=${lib.getExe' util-linux "flock"}"
    "HOSTNAMECMD=${lib.getExe' net-tools "hostname"}"
    "IP=${lib.getExe' iproute2 "ip"}"
    "IP6TABLES=${lib.getExe' iptables "ip6tables"}"
    "IP6TABLES_RESTORE=${lib.getExe' iptables "ip6tables-restore"}"
    "IP6TABLES_SAVE=${lib.getExe' iptables "ip6tables-save"}"
    "IPRANGE=${lib.getExe' iprange "iprange"}"
    "IPTABLES=${lib.getExe' iptables "iptables"}"
    "IPTABLES_RESTORE=${lib.getExe' iptables "iptables-restore"}"
    "IPTABLES_SAVE=${lib.getExe' iptables "iptables-save"}"
    "LOGGER=${lib.getExe' util-linux "logger"}"
    "LSMOD=${lib.getExe' kmod "lsmod"}"
    "MODPROBE=${lib.getExe' kmod "modprobe"}"
    "MORE=${lib.getExe' util-linux "more"}"
    "PING=${lib.getExe' iputils "ping"}"
    "RENICE=${lib.getExe' util-linux "renice"}"
    "RMMOD=${lib.getExe' kmod "rmmod"}"
    "SS=${lib.getExe' iproute2 "ss"}"
    "SYSCTL=${lib.getExe' procps "sysctl"}"
    "TC=${lib.getExe' iproute2 "tc"}"
    "TCPDUMP=${lib.getExe' tcpdump "tcpdump"}"
    "TRACEROUTE=${lib.getExe' traceroute "traceroute"}"
    "WHOIS=${lib.getExe' whois "whois"}"
  ]
  ++ lib.optionals onlyQOS [ "--disable-firehol" ];

  meta = {
    description = "Firewall for humans";
    longDescription = ''
      FireHOL, an iptables stateful packet filtering firewall for humans!
      FireQOS, a TC based bandwidth shaper for humans!
    '';
    homepage = "https://firehol.org/";
    license = lib.licenses.gpl2;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
}

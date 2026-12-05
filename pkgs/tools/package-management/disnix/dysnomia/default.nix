{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  netcat,

  # Optional packages
  systemd ? null,
  ejabberd ? null,
  mariadb ? null,
  libpq ? null,
  subversion ? null,
  mongodb ? null,
  mongodb-tools ? null,
  influxdb ? null,
  supervisor ? null,
  docker ? null,
  nginx ? null,
  s6-rc ? null,
  xinetd ? null,

  # Configuration flags
  enableApacheWebApplication ? false,
  enableAxis2WebService ? false,
  enableEjabberdDump ? false,
  enableMySQLDatabase ? false,
  enablePostgreSQLDatabase ? false,
  enableSubversionRepository ? false,
  enableTomcatWebApplication ? false,
  enableMongoDatabase ? false,
  enableInfluxDatabase ? false,
  enableSupervisordProgram ? false,
  enableDockerContainer ? false,
  enableNginxWebApplication ? false,
  enableXinetdService ? false,
  enableS6RCService ? false,
  enableLegacy ? false,
  catalinaBaseDir ? "/var/tomcat",
  jobTemplate ? "systemd",
  getopt,
}:

assert enableMySQLDatabase -> mariadb != null;
assert enablePostgreSQLDatabase -> libpq != null;
assert enableSubversionRepository -> subversion != null;
assert enableEjabberdDump -> ejabberd != null;
assert enableMongoDatabase -> (mongodb != null && mongodb-tools != null);
assert enableInfluxDatabase -> influxdb != null;
assert enableSupervisordProgram -> supervisor != null;
assert enableDockerContainer -> docker != null;
assert enableNginxWebApplication -> nginx != null;
assert enableS6RCService -> s6-rc != null;
assert enableXinetdService -> xinetd != null;

stdenv.mkDerivation rec {
  pname = "dysnomia";
  version = "0.10.2";
  src = fetchurl {
    url = "https://github.com/svanderburg/dysnomia/releases/download/dysnomia-${version}/dysnomia-${version}.tar.gz";
    sha256 = "08ijqbijs2h584dvsb3z858ha385fqd5jfxc51lks9lxxv0sfkr4";
  };

  configureFlags = [
    (if enableApacheWebApplication then "--with-apache" else "--without-apache")
    (if enableAxis2WebService then "--with-axis2" else "--without-axis2")
    (if enableEjabberdDump then "--with-ejabberd" else "--without-ejabberd")
    (if enableMySQLDatabase then "--with-mysql" else "--without-mysql")
    (if enablePostgreSQLDatabase then "--with-postgresql" else "--without-postgresql")
    (if enableSubversionRepository then "--with-subversion" else "--without-subversion")
    (if enableTomcatWebApplication then "--with-tomcat=${catalinaBaseDir}" else "--without-tomcat")
    (if enableMongoDatabase then "--with-mongodb" else "--without-mongodb")
    (if enableInfluxDatabase then "--with-influxdb" else "--without-influxdb")
    (if enableSupervisordProgram then "--with-supervisord" else "--without-supervisord")
    (if enableDockerContainer then "--with-docker" else "--without-docker")
    (if enableNginxWebApplication then "--with-nginx" else "--without-nginx")
    (if enableXinetdService then "--with-xinetd" else "--without-xinetd")
    (if enableS6RCService then "--with-s6-rc" else "--without-s6-rc")
    (if stdenv.hostPlatform.isDarwin then "--with-launchd" else "--without-launchd")
    "--with-job-template=${jobTemplate}"
    # Runtime tools that configure otherwise looks up in PATH
    "ac_cv_path_getopt=${lib.getExe getopt}"
    "ac_cv_path_nc=${lib.getExe' netcat "nc"}"
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux "ac_cv_path_systemctl=${lib.getExe' systemd "systemctl"}"
  ++ lib.optional enableEjabberdDump "ac_cv_path_ejabberdctl=${lib.getExe' ejabberd "ejabberdctl"}"
  ++ lib.optionals enableMySQLDatabase [
    "ac_cv_path_mysql=${lib.getExe' mariadb "mysql"}"
    "ac_cv_path_mysqldump=${lib.getExe' mariadb "mysqldump"}"
  ]
  ++ lib.optional enableSubversionRepository "ac_cv_path_svnadmin=${lib.getExe' subversion "svnadmin"}"
  ++ lib.optionals enableMongoDatabase [
    "ac_cv_path_mongo=${lib.getExe' mongodb "mongo"}"
    "ac_cv_path_mongodump=${lib.getExe' mongodb-tools "mongodump"}"
    "ac_cv_path_mongorestore=${lib.getExe' mongodb-tools "mongorestore"}"
  ]
  ++ lib.optionals enableInfluxDatabase [
    "ac_cv_path_influx=${lib.getExe' influxdb "influx"}"
    "ac_cv_path_influxd=${lib.getExe' influxdb "influxd"}"
  ]
  ++ lib.optional enableSupervisordProgram "ac_cv_path_supervisorctl=${lib.getExe' supervisor "supervisorctl"}"
  ++ lib.optional enableDockerContainer "ac_cv_path_docker=${lib.getExe' docker "docker"}"
  ++ lib.optionals enableS6RCService [
    "ac_cv_path_s6_rc=${lib.getExe' s6-rc "s6-rc"}"
    "ac_cv_path_s6_rc_init=${lib.getExe' s6-rc "s6-rc-init"}"
    "ac_cv_path_s6_rc_update=${lib.getExe' s6-rc "s6-rc-update"}"
    "ac_cv_path_s6_rc_compile=${lib.getExe' s6-rc "s6-rc-compile"}"
  ]
  ++ lib.optional enableXinetdService "ac_cv_path_xinetd=${lib.getExe' xinetd "xinetd"}"
  ++ lib.optional enableLegacy "--enable-legacy";

  strictDeps = true;

  buildInputs = [
    bashNonInteractive # Shebangs of the installed scripts
    getopt
    netcat
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux systemd
  ++ lib.optional enableEjabberdDump ejabberd
  ++ lib.optional enableMySQLDatabase mariadb.out
  ++ lib.optional enablePostgreSQLDatabase libpq
  ++ lib.optional enableSubversionRepository subversion
  ++ lib.optionals enableMongoDatabase [
    mongodb
    mongodb-tools
  ]
  ++ lib.optional enableInfluxDatabase influxdb
  ++ lib.optional enableSupervisordProgram supervisor
  ++ lib.optional enableDockerContainer docker
  ++ lib.optional enableNginxWebApplication nginx
  ++ lib.optional enableS6RCService s6-rc
  ++ lib.optional enableXinetdService xinetd;

  meta = {
    description = "Automated deployment of mutable components and services for Disnix";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
}

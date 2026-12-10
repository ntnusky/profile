# Configures a database-connection for the FASIT API
define profile::services::fasit::config::database (
  String            $database_host,
  String            $database_user,
  String            $database_password,
  String            $database_name = $name,
  Integer[0,65535]  $database_port = 3306,
  Optional[String]  $service = undef,
  Optional[String]  $region = undef,
) {
  include ::profile::services::fasit::deps

  if($service) {
    $servicename = $service
  } else {
    $servicename = $name
  }

  if($region) {
    $section = "database_${servicename}_${region}"
  } else {
    $section = "database_${servicename}"
  }

  $common = {
    'ensure'  => 'present',
    'path'    => '/etc/fasit/settings.ini',
    'section' => $section,
    'tag'     => 'fasit-config',
  }

  ini_setting {
    "fasit-db-${name}-host":
      setting => 'dbhost',
      value   => $database_host,
      *       => $common;
    "fasit-db-${name}-user":
      setting => 'dbuser',
      value   => $database_user,
      *       => $common;
    "fasit-db-${name}-password":
      setting   => 'dbpass',
      show_diff => false,
      value     => $database_password,
      *         => $common;
    "fasit-db-${name}-name":
      setting => 'dbname',
      value   => $database_name,
      *       => $common;
    "fasit-db-${name}-port":
      setting => 'dbport',
      value   => $database_port,
      *       => $common;
  }
}

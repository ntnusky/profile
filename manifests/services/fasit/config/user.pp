# Configures a user for the FASIT API
define profile::services::fasit::config::user (
  String            $key,
) {
  include ::profile::services::fasit::deps

  ini_setting { "fasit-user-${name}":
    ensure  => 'present',
    section => 'users',
    path    => '/etc/fasit/settings.ini',
    setting => $name,
    tag     => 'fasit-config',
    value   => $key,
  }
}

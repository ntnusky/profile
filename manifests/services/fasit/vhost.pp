# Configures an apache2 virtual-host for the FASIT API 
class profile::services::fasit::vhost (
  String                   $hostname,
  Integer                  $processes = $::facts['processors']['count'],
  Optional[String]         $access_log_format = undef,
  Variant[String, Boolean] $cert = false,
  Variant[String, Boolean] $key = false,
){
  include ::profile::services::fasit::deps

  if($cert) {
    $tls_options = {
      'port'     => 443,
      'ssl'      => true,
      'ssl_cert' => $cert,
      'ssl_key'  => $key,
    }
  } else {
    $tls_options = {
      'port' => 80,
    }
  }

  apache::vhost { "fasitAPI-${hostname}":
    docroot                     => '/var/lib/fasit',
    servername                  => $hostname,
    tag                         => 'fasit-vhost',
    add_listen                  => false,
    access_log_format           => $access_log_format,
    wsgi_application_group      => '%{GLOBAL}',
    wsgi_daemon_process         => "fasit-${hostname}",
    wsgi_daemon_process_options => {
      processes => $processes,
      threads   => 1,
      user      => 'fasit',
      group     => 'www-data',
    },
    wsgi_pass_authorization     => 'on',
    wsgi_process_group          => "fasit-${hostname}",
    wsgi_script_aliases         => {
      '/' => '/var/lib/fasit/fasit.wsgi',
    },
    *                           => $tls_options,
  }
}


# Configures the fasit API
class profile::services::fasit::config {
  $fernet_key = lookup('profile::fasit::auth::key::fernet', {
    'value_type' => String,
  })

  $logfile = lookup('profile::fasit::log::file', {
    'default_value' => '/var/log/fasit/fasit.log',
    'value_type'    => String,
  })
  $loglevel = lookup('profile::fasit::log::level', {
    'default_value' => 'INFO',
    'value_type'    => Enum['DEBUG', 'INFO', 'WARNING', 'ERROR', 'FATAL'],
  })
  $origin = lookup('profile::fasit::cors::origin', {
    'default_value' => '*',
    'value_type'    => String,
  })

  $databases = lookup('profile::fasit::databases', {
    'value_type'    => Hash[String, Hash[String, String]],
  })
  $users = lookup('profile::fasit::users', {
    'value_type'    => Hash[String, String],
  })

  include ::profile::services::fasit::deps

  $common = {
    'ensure' => 'present',
    'path'   => '/etc/fasit/settings.ini',
    'tag'    => 'fasit-config',
  }

  ini_setting {
    'fasit-fernet-key':
      section   => 'auth',
      setting   => 'fernet-key',
      show_diff => false,
      value     => $fernet_key,
      *         => $common;
    'fasit-logfile':
      section => 'logging',
      setting => 'logfile',
      value   => $logfile,
      *       => $common;
    'fasit-loglevel':
      section => 'logging',
      setting => 'loglevel',
      value   => $loglevel,
      *       => $common;
    'fasit-cors':
      section => 'cors',
      setting => 'origin',
      value   => $origin,
      *       => $common;
  }

  $databases.each | $dbname, $data | {
    ::profile::services::fasit::config::database { $dbname:
      database_host     => $data['host'],
      database_port     => pick($data['port'], 3306),
      database_name     => $data['name'],
      database_user     => $data['user'],
      database_password => $data['password'],
      service           => $data['service'],
      region            => $data['region'],
    }
  }

  $users.each | $username, $key | {
    ::profile::services::fasit::config::user { $username:
      key => $key,
    }
  }
}

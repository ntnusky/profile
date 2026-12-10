# This class installs and configures remote-logging for our servers.
# TODO: If the repo-handling is fixed in puppet-filebeat by time of
# our prouction rollout, revert our manual repo management
class profile::baseconfig::logging {
  $loggservers = lookup('profile::logstash::servers', {
    'value_type'    => Variant[Boolean, Array[String]],
    'default_value' => false,
  })
  $filebeat_version = lookup('profile::filebeat::version', {
    'value_type'    => String,
    'default_value' => '7',
  })
  $repo_url = "https://artifacts.elastic.co/packages/${filebeat_version}.x/apt"

  # Only set up remote-logging if there are defined any log-servers in hiera.
  if $loggservers{
    include ::profile::baseconfig::logging::system

    if !defined(Exec['import-elastic-gpg-key']) {
      exec { 'import-elastic-gpg-key':
        command => 'wget -qO - https://artifacts.elastic.co/GPG-KEY-elasticsearch | gpg --dearmor > /etc/apt/keyrings/elastic-archive-keyring.gpg',
        creates => '/etc/apt/keyrings/elastic-archive-keyring.gpg',
        path    => [ '/bin', '/usr/bin', '/sbin', '/usr/sbin' ],
        notify  => Exec['apt_update'],
      }
    }

    if !defined(Apt::Source['beats']) {
      apt::source { 'beats':
        ensure   => 'present',
        location => $repo_url,
        release  => 'stable',
        repos    => 'main',
        keyring  => '/etc/apt/keyrings/elastic-archive-keyring.gpg',
        require  => Exec['import-elastic-gpg-key'],
        notify   => Exec['apt_update'],
      }
    }

    # Install and configure filebeat.
    class { 'filebeat':
      enable_conf_modules => true,
      major_version       => $filebeat_version,
      manage_repo         => false,
      outputs             => {
        'logstash' => {
          'hosts'       => $loggservers,
          'loadbalance' => true,
        },
      },
      require             => Apt::Source['beats'],
    }

    Apt::Source['beats'] -> Exec['apt_update'] -> Class['filebeat']
  }
}

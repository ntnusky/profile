# Installs the fast api
class profile::services::fasit::install {
  include ::profile::services::fasit::deps

  package { 'fasit-api':
    ensure => 'present',
    tag    => 'fasit-package',
  }
}

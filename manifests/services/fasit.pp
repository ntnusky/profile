# Installs and configures the fasit API
class profile::services::fasit {
  $hostname = lookup('profile::fasit::hostname')

  include ::profile::services::apache
  include ::profile::services::fasit::config
  include ::profile::services::fasit::haproxy::backend
  include ::profile::services::fasit::install

  class { '::profile::services::fasit::vhost':
    hostname          => $hostname,
    access_log_format => 'forwarded',
  }
}

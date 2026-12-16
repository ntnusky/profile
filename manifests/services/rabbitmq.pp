# Installs and configures a rabbitmq server for our openstack environment.
class profile::services::rabbitmq {
  # Rabbit credentials
  $rabbituser = lookup('profile::rabbitmq::rabbituser')
  $rabbitpass = lookup('profile::rabbitmq::rabbitpass')
  $secret     = lookup('profile::rabbitmq::rabbitsecret')
  $cluster_nodes = lookup('profile::rabbitmq::servers', {
    'default_value' => false,
  })
  $management_netv6 = lookup('profile::networks::management::ipv6::prefix', {
    'default_value' => false,
  })

  #require ::profile::services::erlang
  include ::profile::services::rabbitmq::firewall
  include ::profile::services::rabbitmq::sudo

  if ( $cluster_nodes ) {
    $cluster_config = {
      cluster       => {
        'name'      => 'openstack-cluster',
        'init_node' => $cluster_nodes[0],
      },
      config_cluster => true,
      cluster_nodes  =>  $cluster_nodes,
    }

    rabbitmq_policy { 'ha-all@/':
      pattern    => '^(?!amq\.).*',
      definition => {
        'ha-mode' => 'all',
      },
      require    => Class['rabbitmq'],
    }

    rabbitmq_policy { 'quorum-policy@openstack':
      applyto    => 'quorum_queues',
      pattern    => '^(?!amq\.).*',
      definition => {
        'expires'     => '86400000',
        'message-ttl' => '600000',
      },
      require    => Class['rabbitmq'],
    }

    rabbitmq_policy { 'stream-policy@openstack':
      applyto    => 'streams',
      pattern    => '.*_fanout.*',
      definition => {
        'max-length-bytes'              => '15000000',
        'stream-max-segment-size-bytes' => '5000000',
      },
      require    => Class['rabbitmq'],
    }
  } else {
    $cluster_config = {}
  }

  if ( $management_netv6 ) {
    $ipv6 = true
  } else {
    $ipv6 = false
  }

  class { '::rabbitmq':
    erlang_cookie            => $secret,
    manage_python            => false,
    repos_ensure             => true,
    wipe_db_on_cookie_change => true,
    ipv6                     => $ipv6,
    *                        => $cluster_config,
  }
  -> rabbitmq_user { $rabbituser:
    admin    => true,
    password => $rabbitpass,
    provider => 'rabbitmqctl',
  }
  -> rabbitmq_vhost { 'openstack':
    ensure             => present,
    default_queue_type => 'quorum',
  }
  -> rabbitmq_user_permissions { "${rabbituser}@/":
    configure_permission => '.*',
    write_permission     => '.*',
    read_permission      => '.*',
    provider             => 'rabbitmqctl',
  }
  -> rabbitmq_user_permissions { "${rabbituser}@openstack":
    configure_permission => '.*',
    write_permission     => '.*',
    read_permission      => '.*',
    provider             => 'rabbitmqctl',
  }
  profile::utilities::logging::module { 'rabbitmq' :
    content => [{
      'module' => 'rabbitmq',
      'log'    => {
        'enabled'   => true,
        'var.paths' => [ "/var/log/rabbitmq/rabbit@${::facts['networking']['hostname']}.log" ],
      },
    }]
  }
}

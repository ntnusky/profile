# Configures the apt-repo for the duo packages
class profile::baseconfig::duo::apt {
  $location = lookup('profile::duo::apt::location', {
    'default_value' => 'https://pkg.duosecurity.com/Ubuntu',
    'value_type'    => Stdlib::HTTPUrl,
  })
  $key_source = lookup('profile::duo::apt::key::source', {
    'default_value' => 'https://duo.com/DUO-GPG-PUBLIC-KEY.asc',
    'value_type'    => Stdlib::HTTPUrl,
  })

  apt::source { 'duo':
    architecture => 'amd64',
    comment      => '',
    location     => $location,
    key          => {
      name   => 'DUO-GPG-PUBLIC-KEY.asc',
      source => $key_source,
    },
    notify       => Exec['apt_update'],
  }
}

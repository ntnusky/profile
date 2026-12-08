# Haproxy backend for fasit
class profile::services::fasit::haproxy::backend {
  $if = lookup('profile::interfaces::management', {
    'default_value' => $::sl2['server']['primary_interface']['name'],
    'value_type'    => String,
  })

  ::profile::services::haproxy::backend { 'Shiftleader2':
    backend   => 'bk_fasit2',
    interface => $if,
    options   => [ 'check inter 5s', ],
    port      => '80',
  }
}

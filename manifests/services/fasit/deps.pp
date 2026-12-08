# Anchors for the Fasit service
class profile::services::fasit::deps {
  require shiftleader::apt

  # The deb is distributed in the same repo as shiftleader.
  Apt::Source<| tag == 'shiftleader-repo' |>
  -> anchor {'profile::fasit::install::begin' : }
  -> Package<| tag == 'fasit-package' |>
  ~> anchor { 'profile::fasit::install::end': }
  -> anchor { 'profile::fasit::config::begin': }
  -> Apache::Vhost<| tag == 'fasit-vhost' |>
  -> Ini_setting<| tag == 'fasit-config' |>
  ~> anchor { 'profile::fasit::service::begin': }
  ~> anchor { 'profile::fasit::service::end': }

  # Make config-changes in profile::fasit restart the webserver as well.
  Anchor['profile::fasit::service::begin']
  ~> Service<| name == 'apache2' |>
}

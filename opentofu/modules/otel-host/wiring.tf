# This file derives package URLs and systemd restart triggers that modules/otel-host supplies to linux resources.

locals {
  otelcol_version_bare = trimprefix(local.otelcol_version, local.otelcol_version_prefix)
  otelcol_deb_url      = format(local.otelcol_url_format, local.otelcol_version, local.otelcol_version_bare)
  otelcol_install_triggers = {
    sha256 = local.otelcol_sha256
  }
  otelcol_unit_triggers = {
    deb    = local.otelcol_sha256
    config = linux_file.config.sha256
  }
}

# This file wires monitoring contracts and derives package URLs, OTLP endpoints, and systemd restart triggers that modules/otel-host supplies to linux resources.

module "contracts" {
  source = "../contracts/global"
}

module "monitoring_contracts" {
  source      = "../contracts/monitoring"
  root_domain = module.contracts.root_domain
}

locals {
  otelcol_version_bare    = trimprefix(local.otelcol_version, local.otelcol_version_prefix)
  otelcol_deb_url         = format(local.otelcol_url_format, local.otelcol_version, local.otelcol_version_bare)
  effective_otlp_endpoint = coalesce(var.otlp_endpoint, module.monitoring_contracts.otlp_grpc_endpoint)
  otelcol_install_triggers = {
    sha256 = local.otelcol_sha256
  }
  otelcol_unit_triggers = {
    deb    = local.otelcol_sha256
    config = linux_file.config.sha256
  }
}

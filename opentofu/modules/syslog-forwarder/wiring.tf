# This file wires monitoring contracts and resolves default syslog collector hostname and port for modules/syslog-forwarder.

module "contracts" {
  source = "../contracts/global"
}

module "monitoring_contracts" {
  source      = "../contracts/monitoring"
  root_domain = module.contracts.root_domain
}

locals {
  effective_target = coalesce(var.target, module.monitoring_contracts.otel_hostname)
  effective_port   = coalesce(var.port, module.monitoring_contracts.syslog_port)
}

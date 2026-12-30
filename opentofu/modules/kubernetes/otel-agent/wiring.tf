# This file wires monitoring contracts and derives optional namespace creation sets and resolved OTLP endpoints for modules/kubernetes/otel-agent.

module "contracts" {
  source = "../../contracts/global"
}

module "monitoring_contracts" {
  source      = "../../contracts/monitoring"
  root_domain = module.contracts.root_domain
}

locals {
  created_namespaces = toset(compact([
    lookup({ (local.create_namespace_true) = var.namespace }, tostring(var.create_namespace), local.namespace_null),
  ]))
  effective_namespace     = var.namespace
  effective_otlp_endpoint = coalesce(var.otlp_endpoint, module.monitoring_contracts.otlp_grpc_endpoint)
}

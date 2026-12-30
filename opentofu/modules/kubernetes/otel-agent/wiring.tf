# This file derives optional namespace creation sets and resolved namespace names for modules/kubernetes/otel-agent.

locals {
  created_namespaces = toset(compact([
    lookup({ (local.create_namespace_true) = var.namespace }, tostring(var.create_namespace), local.namespace_null),
  ]))
  effective_namespace = var.namespace
}

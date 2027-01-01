# This file derives host-independent monitoring ingest hostnames and endpoint addresses from subdomain, port, and root domain inputs.

module "telemetry_tls" {
  source = "../telemetry-tls"
}

locals {
  otel_hostname      = format(local.hostname_format, local.otel_subdomain, var.root_domain)
  otlp_grpc_endpoint = format(local.endpoint_format, local.otel_hostname, module.telemetry_tls.grpc_port)
}

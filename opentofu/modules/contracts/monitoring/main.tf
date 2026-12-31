# This file defines host-independent monitoring ingest hostnames and port constants that DNS, Kubernetes agents, and Proxmox host telemetry modules share.

variable "root_domain" {
  type = string
}

locals {
  otel_subdomain  = "otel.infra"
  hostname_format = "%s.%s"
  endpoint_format = "%s:%d"
}

output "otel_hostname" {
  value = local.otel_hostname
}

output "otlp_grpc_port" {
  value = module.telemetry_tls.grpc_port
}

output "otlp_http_port" {
  value = module.telemetry_tls.http_port
}

output "syslog_port" {
  value = module.telemetry_tls.syslog_port
}

output "otlp_grpc_endpoint" {
  value = local.otlp_grpc_endpoint
}

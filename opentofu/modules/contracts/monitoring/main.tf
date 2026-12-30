# This file defines host-independent monitoring ingest hostnames and port constants that DNS, Kubernetes agents, and Proxmox host telemetry modules share.

variable "root_domain" {
  type = string
}

locals {
  otel_subdomain  = "otel.infra"
  hostname_format = "%s.%s"
  endpoint_format = "%s:%d"
  otlp_grpc_port  = 4317
  otlp_http_port  = 4318
  syslog_port     = 5514
}

output "otel_hostname" {
  value = local.otel_hostname
}

output "otlp_grpc_port" {
  value = local.otlp_grpc_port
}

output "otlp_http_port" {
  value = local.otlp_http_port
}

output "syslog_port" {
  value = local.syslog_port
}

output "otlp_grpc_endpoint" {
  value = local.otlp_grpc_endpoint
}

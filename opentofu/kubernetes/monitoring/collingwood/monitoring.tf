# This file defines OpenTelemetry agent settings that kubernetes/monitoring/collingwood passes to module.otel_agent for local cluster telemetry collection.

locals {
  otel_agent_cluster_name     = "monitoring-collingwood"
  otel_agent_create_namespace = false
  otel_agent_otlp_endpoint    = "clickstack-otel-collector.monitoring.svc.cluster.local:14317"
}

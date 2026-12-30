# This file defines OpenTelemetry agent settings that kubernetes/tack-qa/suburban passes to module.otel_agent for centralized telemetry collection.

locals {
  otel_agent_cluster_name     = "tack-qa-suburban"
  otel_agent_scrape_namespace = "tack"
}

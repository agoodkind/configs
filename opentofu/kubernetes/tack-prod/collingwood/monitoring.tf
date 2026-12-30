# This file defines monitoring namespace and OpenTelemetry agent settings that kubernetes/tack-prod/collingwood deploys for centralized telemetry collection.

locals {
  monitoring_namespace        = "monitoring"
  monitoring_scrape_namespace = "tack"
  otel_agent_cluster_name     = "tack-prod-collingwood"
  otel_agent_create_namespace = false
}

resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = local.monitoring_namespace
  }

  depends_on = [module.k3s]
}

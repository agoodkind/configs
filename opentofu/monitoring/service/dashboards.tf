# This file defines baseline homelab Grafana dashboard ConfigMap resources that monitoring/service mounts into Grafana.

locals {
  grafana_dashboards_configmap_name = "grafana-dashboards-homelab"
  grafana_dashboard_provider_name   = "homelab"
  grafana_dashboard_folder_name     = "Homelab"
}

resource "kubernetes_config_map_v1" "grafana_dashboards" {
  metadata {
    name      = local.grafana_dashboards_configmap_name
    namespace = local.namespace
  }

  data = {
    "homelab-clusters.json"    = file("${path.module}/files/dashboards/homelab-clusters.json")
    "tidb-log-backup.json"     = file("${path.module}/files/dashboards/tidb-log-backup.json")
    "homelab-logs-syslog.json" = file("${path.module}/files/dashboards/homelab-logs-syslog.json")
  }
}

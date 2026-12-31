# This file defines Grafana Helm release that monitoring/service deploys with Cloudflare Access OIDC SSO, ClickHouse and Prometheus datasources, and SMTP2GO alerting.

locals {
  grafana_release_name              = "grafana"
  grafana_chart_repository          = "oci://ghcr.io/grafana-community/helm-charts"
  grafana_chart_name                = "grafana"
  grafana_chart_version             = "15.9.0"
  grafana_helm_timeout              = 600
  grafana_storage_size              = "5Gi"
  grafana_root_url                  = "https://grafana.infra.goodkind.io"
  grafana_clickhouse_plugin_name    = "grafana-clickhouse-datasource"
  grafana_clickhouse_plugin_version = "4.26.0"
  grafana_plugin_spec_format        = "%s@%s"
  grafana_prometheus_url            = "http://prometheus-kube-prometheus-prometheus.monitoring.svc.cluster.local:9090"
  grafana_clickhouse_host           = "clickstack-clickhouse-clickhouse-headless.monitoring.svc.cluster.local"
  grafana_clickhouse_port           = 9000
  grafana_clickhouse_user           = "app"
  grafana_clickhouse_database       = "default"
  grafana_oidc_auth_suffix          = "/authorization"
  grafana_oidc_token_suffix         = "/token"
  grafana_oidc_userinfo_suffix      = "/userinfo"
}

resource "helm_release" "grafana" {
  name       = local.grafana_release_name
  namespace  = local.namespace
  repository = local.grafana_chart_repository
  chart      = local.grafana_chart_name
  version    = local.grafana_chart_version
  atomic     = true
  wait       = true
  timeout    = local.grafana_helm_timeout

  values = [
    templatefile("${path.module}/files/grafana-values.yaml.tftpl", {
      storage_class       = local.storage_class_name
      storage_size        = local.grafana_storage_size
      admin_secret_name   = local.grafana_admin_secret_name
      env_secret_name     = local.grafana_env_secret_name
      clickhouse_plugin   = local.grafana_clickhouse_plugin_spec
      root_url            = local.grafana_root_url
      admin_group         = local.admin_group
      smtp_host           = local.smtp_smarthost
      smtp_user           = local.grafana_smtp_username
      smtp_from_address   = local.grafana_smtp_from
      prometheus_url      = local.grafana_prometheus_url
      clickhouse_host     = local.grafana_clickhouse_host
      clickhouse_port     = local.grafana_clickhouse_port
      clickhouse_user     = local.grafana_clickhouse_user
      clickhouse_database = local.grafana_clickhouse_database
      dashboard_provider  = local.grafana_dashboard_provider_name
      dashboard_folder    = local.grafana_dashboard_folder_name
      dashboard_configmap = one(kubernetes_config_map_v1.grafana_dashboards.metadata).name
    }),
  ]

  depends_on = [
    helm_release.clickstack,
    helm_release.prometheus,
    kubernetes_secret_v1.grafana_admin,
    kubernetes_secret_v1.grafana_env,
    kubernetes_config_map_v1.grafana_dashboards,
  ]
}

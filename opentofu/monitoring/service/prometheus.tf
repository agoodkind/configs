# This file defines Prometheus and Alertmanager Helm release that monitoring/service deploys with remote-write ingestion, SMTP2GO email routing, and migrated TiDB log backup alert rules.

locals {
  prometheus_release_name     = "prometheus"
  prometheus_chart_repository = "oci://ghcr.io/prometheus-community/charts"
  prometheus_chart_name       = "kube-prometheus-stack"
  prometheus_chart_version    = "96.13.1"
  prometheus_helm_timeout     = 600
  prometheus_storage_size     = "10Gi"
  alertmanager_storage_size   = "2Gi"
  prometheus_retention        = "15d"
}

resource "helm_release" "prometheus" {
  name       = local.prometheus_release_name
  namespace  = local.namespace
  repository = local.prometheus_chart_repository
  chart      = local.prometheus_chart_name
  version    = local.prometheus_chart_version
  atomic     = true
  wait       = true
  timeout    = local.prometheus_helm_timeout

  values = [
    templatefile("${path.module}/files/prometheus-values.yaml.tftpl", {
      storage_class            = local.storage_class_name
      prometheus_storage       = local.prometheus_storage_size
      alertmanager_storage     = local.alertmanager_storage_size
      retention                = local.prometheus_retention
      alertmanager_smarthost   = local.smtp_smarthost
      alertmanager_smtp_from   = local.alertmanager_smtp_from
      alertmanager_smtp_user   = local.alertmanager_smtp_username
      alertmanager_secret_name = local.alertmanager_smtp_secret_name
      alertmanager_secret_key  = local.alertmanager_smtp_secret_key
      alertmanager_recipient   = local.alert_recipient
    }),
  ]

  depends_on = [kubernetes_secret_v1.alertmanager_smtp]
}

# This file defines monitoring namespace, Alertmanager SMTP2GO credentials, and kube-prometheus-stack Helm release that kubernetes/tack-prod/collingwood deploys for TiDB log backup alerting.

locals {
  monitoring_namespace            = "monitoring"
  monitoring_release_name         = "kube-prometheus-stack"
  monitoring_chart_repository     = "oci://ghcr.io/prometheus-community/charts"
  monitoring_chart_name           = "kube-prometheus-stack"
  monitoring_chart_version        = "96.13.1"
  monitoring_helm_timeout         = 900
  monitoring_storage_class        = "local-path-retain"
  monitoring_prometheus_storage   = "10Gi"
  monitoring_alertmanager_storage = "2Gi"
  monitoring_retention            = "15d"
  monitoring_scrape_namespace     = "tack"
  otel_agent_cluster_name         = "tack-prod-collingwood"
  otel_agent_create_namespace     = false
  alertmanager_smtp_username      = "alertmanager-tack-prod-collingwood"
  alertmanager_smtp_from_local    = "alertmanager-tack-prod"
  alertmanager_smtp_from_format   = "%s@%s"
  alertmanager_smarthost_format   = "%s:%s"
  alertmanager_smtp_secret_name   = "alertmanager-smtp"
  alertmanager_smtp_secret_key    = "password"
  alertmanager_smtp_revision      = 1
  alertmanager_password_length    = 32
  alertmanager_password_special   = false
}

resource "kubernetes_namespace_v1" "monitoring" {
  metadata {
    name = local.monitoring_namespace
  }

  depends_on = [module.k3s]
}

ephemeral "random_password" "alertmanager_smtp" {
  length  = local.alertmanager_password_length
  special = local.alertmanager_password_special
}

resource "smtp2go_user" "alertmanager" {
  username            = local.alertmanager_smtp_username
  password_wo         = ephemeral.random_password.alertmanager_smtp.result
  password_wo_version = local.alertmanager_smtp_revision
}

resource "kubernetes_secret_v1" "alertmanager_smtp" {
  metadata {
    name      = local.alertmanager_smtp_secret_name
    namespace = one(kubernetes_namespace_v1.monitoring.metadata).name
  }

  data_wo = {
    (local.alertmanager_smtp_secret_key) = ephemeral.random_password.alertmanager_smtp.result
  }
  data_wo_revision = local.alertmanager_smtp_revision

  depends_on = [smtp2go_user.alertmanager]
}

resource "helm_release" "kube_prometheus_stack" {
  name       = local.monitoring_release_name
  namespace  = one(kubernetes_namespace_v1.monitoring.metadata).name
  repository = local.monitoring_chart_repository
  chart      = local.monitoring_chart_name
  version    = local.monitoring_chart_version
  atomic     = true
  wait       = true
  timeout    = local.monitoring_helm_timeout

  values = [
    templatefile("${path.module}/files/monitoring-values.yaml.tftpl", {
      storage_class            = local.monitoring_storage_class
      prometheus_storage       = local.monitoring_prometheus_storage
      alertmanager_storage     = local.monitoring_alertmanager_storage
      retention                = local.monitoring_retention
      scrape_namespace         = local.monitoring_scrape_namespace
      alertmanager_smarthost   = local.alertmanager_smarthost
      alertmanager_smtp_from   = local.alertmanager_smtp_from
      alertmanager_smtp_user   = local.alertmanager_smtp_username
      alertmanager_secret_name = local.alertmanager_smtp_secret_name
      alertmanager_secret_key  = local.alertmanager_smtp_secret_key
      alertmanager_recipient   = local.alertmanager_recipient
    }),
  ]

  depends_on = [
    module.tack_cluster,
    kubernetes_secret_v1.alertmanager_smtp,
  ]
}

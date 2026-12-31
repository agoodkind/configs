# This file defines OpenTelemetry Collector DaemonSet and Deployment Helm releases that modules/kubernetes/otel-agent installs on homelab K3s clusters.

locals {
  otel_chart_repository = "oci://ghcr.io/open-telemetry/opentelemetry-helm-charts"
  otel_chart_name       = "opentelemetry-collector"
  otel_chart_version    = "0.185.1"
  otel_image_repository = "otel/opentelemetry-collector-k8s"
  otel_agent_name       = "otel-agent"
  otel_cluster_name     = "otel-cluster"
  otel_helm_timeout     = 600
  create_namespace_true = "true"
  namespace_null        = null
}

resource "kubernetes_namespace_v1" "otel" {
  for_each = local.created_namespaces

  metadata {
    name = each.key
  }
}

resource "helm_release" "agent" {
  name       = local.otel_agent_name
  namespace  = local.effective_namespace
  repository = local.otel_chart_repository
  chart      = local.otel_chart_name
  version    = local.otel_chart_version
  atomic     = true
  wait       = true
  timeout    = local.otel_helm_timeout

  values = [
    templatefile("${path.module}/files/agent-values.yaml.tftpl", {
      image_repository = local.otel_image_repository
      cluster_name     = var.cluster_name
      otlp_endpoint    = local.effective_otlp_endpoint
      tls_server_name  = module.monitoring_contracts.otel_hostname
    }),
  ]

  depends_on = [kubernetes_namespace_v1.otel]
}

resource "helm_release" "cluster" {
  name       = local.otel_cluster_name
  namespace  = local.effective_namespace
  repository = local.otel_chart_repository
  chart      = local.otel_chart_name
  version    = local.otel_chart_version
  atomic     = true
  wait       = true
  timeout    = local.otel_helm_timeout

  values = [
    templatefile("${path.module}/files/cluster-values.yaml.tftpl", {
      image_repository  = local.otel_image_repository
      cluster_name      = var.cluster_name
      otlp_endpoint     = local.effective_otlp_endpoint
      tls_server_name   = module.monitoring_contracts.otel_hostname
      scrape_namespaces = var.scrape_namespaces
      scrape_interval   = var.scrape_interval
    }),
  ]

  depends_on = [kubernetes_namespace_v1.otel]
}

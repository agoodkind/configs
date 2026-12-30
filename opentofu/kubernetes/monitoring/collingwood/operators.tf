# This file defines ClickStack and Prometheus Operator Helm releases that kubernetes/monitoring/collingwood installs into namespace monitoring.

locals {
  clickstack_operators_release_name     = "clickstack-operators"
  clickstack_operators_chart_repository = "oci://ghcr.io/clickhouse/charts"
  clickstack_operators_chart_name       = "clickstack-operators"
  clickstack_operators_chart_version    = "1.1.1"
  clickstack_operators_helm_timeout     = 600

  prometheus_operator_release_name     = "prometheus-operator"
  prometheus_operator_chart_repository = "oci://ghcr.io/prometheus-community/charts"
  prometheus_operator_chart_name       = "kube-prometheus-stack"
  prometheus_operator_chart_version    = "96.14.0"
  prometheus_operator_helm_timeout     = 600
}

resource "helm_release" "clickstack_operators" {
  name       = local.clickstack_operators_release_name
  namespace  = one(kubernetes_namespace_v1.monitoring.metadata).name
  repository = local.clickstack_operators_chart_repository
  chart      = local.clickstack_operators_chart_name
  version    = local.clickstack_operators_chart_version
  atomic     = true
  wait       = true
  timeout    = local.clickstack_operators_helm_timeout

  values = [file("${path.module}/files/clickstack-operators-values.yaml")]

  depends_on = [
    kubernetes_config_map_v1.coredns_custom,
    kubernetes_storage_class_v1.local_path_retain,
  ]
}

resource "helm_release" "prometheus_operator" {
  name       = local.prometheus_operator_release_name
  namespace  = one(kubernetes_namespace_v1.monitoring.metadata).name
  repository = local.prometheus_operator_chart_repository
  chart      = local.prometheus_operator_chart_name
  version    = local.prometheus_operator_chart_version
  atomic     = true
  wait       = true
  timeout    = local.prometheus_operator_helm_timeout

  values = [file("${path.module}/files/prometheus-operator-values.yaml")]

  depends_on = [
    kubernetes_config_map_v1.coredns_custom,
    kubernetes_storage_class_v1.local_path_retain,
  ]
}

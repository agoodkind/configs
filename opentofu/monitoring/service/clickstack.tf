# This file defines ClickStack Helm release and SingleStack IPv6 LoadBalancer services that monitoring/service deploys for ClickHouse, HyperDX, MongoDB, and OpenTelemetry Collector ingest.

locals {
  clickstack_release_name     = "clickstack"
  clickstack_chart_repository = "oci://ghcr.io/clickhouse/charts"
  clickstack_chart_name       = "clickstack"
  clickstack_chart_version    = "3.9.1"
  clickstack_helm_timeout     = 420
  storage_class_name          = "local-path-retain"
  clickhouse_storage_size     = "80Gi"
  keeper_storage_size         = "5Gi"
  mongodb_data_storage_size   = "5Gi"
  mongodb_logs_storage_size   = "1Gi"
  clickstack_secret_revision  = 1
  clickstack_frontend_url     = "https://logs.infra.goodkind.io"
  prometheus_remote_write_url = "http://prometheus-kube-prometheus-prometheus.monitoring.svc.cluster.local:9090/api/v1/write"
  otel_tcp_lb_name            = "monitoring-otel-tcp-lb"
  otlp_grpc_port              = 4317
  otlp_http_port              = 4318
  otel_collector_pod_selector = {
    "app.kubernetes.io/name"     = "otel-collector"
    "app.kubernetes.io/instance" = "clickstack"
    "component"                  = "standalone-collector"
  }
}

resource "helm_release" "clickstack" {
  name       = local.clickstack_release_name
  namespace  = local.namespace
  repository = local.clickstack_chart_repository
  chart      = local.clickstack_chart_name
  version    = local.clickstack_chart_version
  atomic     = true
  wait       = true
  timeout    = local.clickstack_helm_timeout

  values = [
    templatefile("${path.module}/files/clickstack-values.yaml.tftpl", {
      frontend_url                = local.clickstack_frontend_url
      storage_class               = local.storage_class_name
      clickhouse_storage_size     = local.clickhouse_storage_size
      keeper_storage_size         = local.keeper_storage_size
      mongodb_data_storage_size   = local.mongodb_data_storage_size
      mongodb_logs_storage_size   = local.mongodb_logs_storage_size
      prometheus_remote_write_url = local.prometheus_remote_write_url
      tls_secret                  = local.telemetry_tls_secret
      grpc_tls_port               = local.grpc_tls_port
      http_tls_port               = local.http_tls_port
    }),
  ]

  set_wo = [
    {
      name  = "clickstack.secrets.HYPERDX_API_KEY"
      value = ephemeral.random_password.hyperdx_api_key.result
    },
    {
      name  = "clickstack.secrets.CLICKHOUSE_PASSWORD"
      value = ephemeral.random_password.clickhouse_collector.result
    },
    {
      name  = "clickstack.secrets.CLICKHOUSE_APP_PASSWORD"
      value = ephemeral.random_password.clickhouse_app.result
    },
    {
      name  = "clickstack.secrets.MONGODB_PASSWORD"
      value = ephemeral.random_password.mongodb.result
    },
  ]
  set_wo_revision = local.clickstack_secret_revision

  depends_on = [helm_release.prometheus, kubernetes_manifest.telemetry_certificate]
}

resource "kubernetes_service_v1" "otel_tcp_lb" {
  metadata {
    name      = local.otel_tcp_lb_name
    namespace = local.namespace
  }

  spec {
    type             = "LoadBalancer"
    ip_family_policy = "SingleStack"
    ip_families      = ["IPv6"]
    selector         = local.otel_collector_pod_selector

    port {
      name        = "otlp-grpc-tls"
      port        = local.grpc_tls_port
      target_port = local.grpc_tls_port
      protocol    = "TCP"
    }

    port {
      name        = "otlp-http-tls"
      port        = local.http_tls_port
      target_port = local.http_tls_port
      protocol    = "TCP"
    }

    port {
      name        = "otlp-grpc"
      port        = local.otlp_grpc_port
      target_port = local.otlp_grpc_port
      protocol    = "TCP"
    }

    port {
      name        = "otlp-http"
      port        = local.otlp_http_port
      target_port = local.otlp_http_port
      protocol    = "TCP"
    }
  }

  depends_on = [helm_release.clickstack]
}

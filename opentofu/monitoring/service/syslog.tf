# This file defines OpenTelemetry Collector contrib syslog release and SingleStack IPv6 LoadBalancer services that monitoring/service deploys for host and network device syslog ingest.

locals {
  syslog_release_name     = "syslog-collector"
  syslog_chart_repository = "oci://ghcr.io/open-telemetry/opentelemetry-helm-charts"
  syslog_chart_name       = "opentelemetry-collector"
  syslog_chart_version    = "0.185.1"
  syslog_image_repository = "otel/opentelemetry-collector-contrib"
  syslog_helm_timeout     = 600
  syslog_otlp_endpoint    = "clickstack-otel-collector.monitoring.svc.cluster.local:14317"
  syslog_port             = 5514
  syslog_tcp_lb_name      = "monitoring-syslog-tcp-lb"
  syslog_udp_lb_name      = "monitoring-syslog-udp-lb"
  syslog_pod_selector = {
    "app.kubernetes.io/name"     = "opentelemetry-collector"
    "app.kubernetes.io/instance" = "syslog-collector"
    "component"                  = "standalone-collector"
  }
}

resource "helm_release" "syslog_collector" {
  name       = local.syslog_release_name
  namespace  = local.namespace
  repository = local.syslog_chart_repository
  chart      = local.syslog_chart_name
  version    = local.syslog_chart_version
  atomic     = true
  wait       = true
  timeout    = local.syslog_helm_timeout

  values = [
    templatefile("${path.module}/files/syslog-values.yaml.tftpl", {
      image_repository = local.syslog_image_repository
      otlp_endpoint    = local.syslog_otlp_endpoint
      tls_server_name  = local.telemetry_hostname
      syslog_port      = local.syslog_port
      syslog_tls_port  = local.syslog_tls_port
      tls_secret       = local.telemetry_tls_secret
    }),
  ]

  depends_on = [helm_release.clickstack]
}

resource "kubernetes_service_v1" "syslog_tcp_lb" {
  metadata {
    name      = local.syslog_tcp_lb_name
    namespace = local.namespace
  }

  spec {
    type             = "LoadBalancer"
    ip_family_policy = "SingleStack"
    ip_families      = ["IPv6"]
    selector         = local.syslog_pod_selector

    port {
      name        = "syslog-tls"
      port        = local.syslog_tls_port
      target_port = local.syslog_tls_port
      protocol    = "TCP"
    }

    port {
      name        = "syslog-tcp"
      port        = local.syslog_port
      target_port = local.syslog_port
      protocol    = "TCP"
    }
  }

  depends_on = [helm_release.syslog_collector]
}

resource "kubernetes_service_v1" "syslog_udp_lb" {
  metadata {
    name      = local.syslog_udp_lb_name
    namespace = local.namespace
  }

  spec {
    type             = "LoadBalancer"
    ip_family_policy = "SingleStack"
    ip_families      = ["IPv6"]
    selector         = local.syslog_pod_selector

    port {
      name        = "syslog-udp"
      port        = local.syslog_port
      target_port = local.syslog_port
      protocol    = "UDP"
    }
  }

  depends_on = [helm_release.syslog_collector]
}

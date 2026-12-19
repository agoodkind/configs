# This file defines Kubernetes Secret and Deployment resources that run cloudflared inside a service namespace without host access.

terraform {
  required_version = ">= 1.11"
  required_providers {
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
  }
}

locals {
  metrics_port = 2000
  nonroot_uid  = 65532
  secret_name  = "${var.name}-token"
}

resource "kubernetes_secret_v1" "token" {
  metadata {
    name      = local.secret_name
    namespace = var.namespace
  }

  data_wo = {
    token = trimspace(var.token)
  }
  data_wo_revision = var.token_version
}

resource "kubernetes_deployment_v1" "cloudflared" {
  metadata {
    name      = var.name
    namespace = var.namespace
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = {
        app = var.name
      }
    }

    template {
      metadata {
        labels = {
          app = var.name
        }
        annotations = {
          "cloudflared.goodkind.io/token-version" = tostring(var.token_version)
        }
      }

      spec {
        automount_service_account_token = false

        security_context {
          run_as_user     = local.nonroot_uid
          run_as_group    = local.nonroot_uid
          fs_group        = local.nonroot_uid
          run_as_non_root = true
        }

        container {
          name  = "cloudflared"
          image = var.image
          args = [
            "tunnel",
            "--no-autoupdate",
            "--edge-ip-version",
            "auto",
            "--protocol",
            "auto",
            "--metrics",
            "[::]:${local.metrics_port}",
            "run",
            "--token-file",
            "/etc/cloudflared/token",
          ]

          port {
            name           = "metrics"
            container_port = local.metrics_port
          }

          security_context {
            allow_privilege_escalation = false
            read_only_root_filesystem  = true

            capabilities {
              drop = ["ALL"]
            }
          }

          startup_probe {
            http_get {
              path = "/ready"
              port = "metrics"
            }
            period_seconds    = 5
            timeout_seconds   = 2
            failure_threshold = 30
          }

          readiness_probe {
            http_get {
              path = "/ready"
              port = "metrics"
            }
            period_seconds    = 5
            timeout_seconds   = 2
            failure_threshold = 3
          }

          liveness_probe {
            http_get {
              path = "/ready"
              port = "metrics"
            }
            period_seconds    = 10
            timeout_seconds   = 2
            failure_threshold = 6
          }

          volume_mount {
            name       = "token"
            mount_path = "/etc/cloudflared"
            read_only  = true
          }
        }

        volume {
          name = "token"

          secret {
            secret_name  = one(kubernetes_secret_v1.token.metadata).name
            default_mode = "0440"
          }
        }
      }
    }
  }

  depends_on = [kubernetes_secret_v1.token]
}

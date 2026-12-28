# This file defines Kubernetes ConfigMap, Service, and Deployment resources that idrac-proxy/service runs inside namespace idrac-proxy.

locals {
  k8s_api_endpoint           = "https://control-k8s.vmnet.collingwood.goodkind.io:6443"
  namespace                  = "idrac-proxy"
  app_name                   = "idrac-proxy"
  image                      = "ghcr.io/agoodkind/idrac-proxy:latest"
  cloudflared_image          = "docker.io/cloudflare/cloudflared:2026.12.2@sha256:1984c699f48667554b8249e4f4953bf3d217ec20a9f6974a3770fb79712087e4"
  team_domain                = "goodkind-io.cloudflareaccess.com"
  listen_addr                = ":8080"
  service_port               = 8080
  replicas                   = 1
  config_map_name            = "idrac-proxy-config"
  config_filename            = "config.json"
  config_mount_path          = "/etc/idrac-proxy"
  config_flag                = "--config=/etc/idrac-proxy/config.json"
  healthz_path               = "/healthz"
  idrac_username             = "root"
  idrac_insecure_skip_verify = true
  r640_idrac_origin          = "https://idrac.r640.management.collingwood.goodkind.io"
  xr11_idrac_origin          = "https://idrac.xr11.management.collingwood.goodkind.io"
  r640_aud_key               = "r640_idrac"
  xr11_aud_key               = "xr11_idrac"
  lookup_default             = null
}

resource "kubernetes_config_map_v1" "config" {
  metadata {
    name      = local.config_map_name
    namespace = local.namespace
  }

  data = {
    (local.config_filename) = local.config_json
  }
}

resource "kubernetes_service_v1" "idrac_proxy" {
  metadata {
    name      = local.app_name
    namespace = local.namespace
  }

  spec {
    selector = {
      app = local.app_name
    }

    port {
      name        = "http"
      port        = local.service_port
      target_port = local.service_port
    }
  }
}

resource "kubernetes_deployment_v1" "idrac_proxy" {
  metadata {
    name      = local.app_name
    namespace = local.namespace
  }

  spec {
    replicas = local.replicas

    selector {
      match_labels = {
        app = local.app_name
      }
    }

    template {
      metadata {
        labels = {
          app = local.app_name
        }
        annotations = {
          "idrac-proxy.goodkind.io/config-sha256"      = local.config_sha256
          "idrac-proxy.goodkind.io/credential-version" = local.secret_revision
        }
      }

      spec {
        automount_service_account_token = false

        container {
          name  = local.app_name
          image = local.image
          args  = [local.config_flag]

          port {
            name           = "http"
            container_port = local.service_port
          }

          env_from {
            secret_ref {
              name = one(kubernetes_secret_v1.idrac_proxy.metadata).name
            }
          }

          readiness_probe {
            http_get {
              path = local.healthz_path
              port = local.service_port
            }
          }

          liveness_probe {
            http_get {
              path = local.healthz_path
              port = local.service_port
            }
          }

          volume_mount {
            name       = "config"
            mount_path = local.config_mount_path
            read_only  = true
          }
        }

        volume {
          name = "config"
          config_map {
            name = one(kubernetes_config_map_v1.config.metadata).name
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_config_map_v1.config,
    kubernetes_secret_v1.idrac_proxy,
    kubernetes_service_v1.idrac_proxy,
  ]
}

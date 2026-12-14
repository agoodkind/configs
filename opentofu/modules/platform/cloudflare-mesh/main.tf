# This file creates Kubernetes Secret and StatefulSet resources that platform/cloudflare-mesh uses to connect a cluster node to Cloudflare Mesh.

resource "kubernetes_secret_v1" "mesh" {
  metadata {
    name      = var.name
    namespace = var.namespace
  }

  data_wo = {
    MESH_NODE_TOKEN = var.token
  }
  data_wo_revision = var.token_version
}

resource "kubernetes_stateful_set_v1" "mesh" {
  metadata {
    name      = var.name
    namespace = var.namespace
  }

  spec {
    service_name = var.name
    replicas     = 1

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
          mesh-token-version = tostring(var.token_version)
        }
      }

      spec {
        host_network = true
        dns_policy   = "ClusterFirstWithHostNet"

        container {
          name  = var.name
          image = var.image

          env {
            name = "MESH_NODE_TOKEN"
            value_from {
              secret_key_ref {
                name = kubernetes_secret_v1.mesh.metadata[0].name
                key  = "MESH_NODE_TOKEN"
              }
            }
          }

          env {
            name  = "SRCNAT_ENABLED"
            value = tostring(var.srcnat_enabled)
          }

          security_context {
            capabilities {
              add = ["NET_ADMIN", "NET_RAW"]
            }
          }

          volume_mount {
            name       = "tun"
            mount_path = "/dev/net/tun"
          }

          volume_mount {
            name       = "mesh-data"
            mount_path = "/var/lib/cloudflare-warp"
          }
        }

        volume {
          name = "tun"
          host_path {
            path = "/dev/net/tun"
            type = "CharDevice"
          }
        }
      }
    }

    volume_claim_template {
      metadata {
        name = "mesh-data"
      }

      spec {
        access_modes = ["ReadWriteOnce"]

        resources {
          requests = {
            storage = var.storage_size
          }
        }
      }
    }
  }

  depends_on = [kubernetes_secret_v1.mesh]
}

# This file defines Kubernetes Secret, ConfigMap, Deployment, and Service resources that modules/tack/application manages through the Kubernetes API.

terraform {
  required_version = ">= 1.11"
  required_providers {
    kubernetes = { source = "hashicorp/kubernetes", version = ">= 3.6.0" }
    pveguest   = { source = "registry.tf.infra.goodkind.io/goodkind/pveguest", version = ">= 0.1.3" }
  }
}

locals {
  application_labels = { app = var.identity.name }
  application_environment = merge(var.application.environment, {
    DATABASE_URL_FILE          = "/run/secrets/DATABASE_URL"
    AUDIT_OPERATOR_DSN_FILE    = "/run/secrets/AUDIT_OPERATOR_DSN"
    OPENSEARCH_PASSWORD_FILE   = "/run/secrets/OPENSEARCH_PASSWORD"
    OPENSEARCH_CURSOR_KEY_FILE = "/run/secrets/OPENSEARCH_CURSOR_KEY"
    OPENSEARCH_CA              = "/etc/tack/search-ca.crt"
    FDB_CLUSTER_FILE           = "/etc/foundationdb/fdb.cluster"
    LOG_JSON_FILE              = "/var/log/tack/app.jsonl"
    LOG_TEXT_FILE              = "/var/log/tack/app.log"
    LOG_COMMAND_DIR            = "/var/log/tack/commands"
  })
  application_secret_revision = (
    var.application_secret_versions.database_url +
    var.application_secret_versions.audit_operator_dsn +
    var.application_secret_versions.search_password +
    var.application_secret_versions.search_cursor_key +
    var.application_secret_versions.search_ca +
    var.application_secret_versions.fdb_bootstrap
  )
  application_credential_keys = [
    "DATABASE_URL",
    "AUDIT_OPERATOR_DSN",
    "OPENSEARCH_PASSWORD",
    "OPENSEARCH_CURSOR_KEY",
  ]
}

resource "kubernetes_secret_v1" "application_secrets" {
  metadata {
    name      = "${var.identity.name}-secrets"
    namespace = var.identity.namespace
  }

  data_wo = {
    DATABASE_URL          = "${chomp(var.application_secrets.database_url)}\n"
    AUDIT_OPERATOR_DSN    = "${chomp(var.application_secrets.audit_operator_dsn)}\n"
    OPENSEARCH_PASSWORD   = "${chomp(var.application_secrets.search_password)}\n"
    OPENSEARCH_CURSOR_KEY = "${chomp(var.application_secrets.search_cursor_key)}\n"
    "search-ca.crt"       = "${chomp(var.application_secrets.search_ca)}\n"
    "fdb.cluster"         = "${chomp(var.application_secrets.fdb_bootstrap)}\n"
  }
  data_wo_revision = local.application_secret_revision
}

resource "kubernetes_config_map_v1" "application_config" {
  metadata {
    name      = "${var.identity.name}-config"
    namespace = var.identity.namespace
  }

  data = {
    "ledger-ca.crt" = var.application.ledger_ca_pem
  }
}

resource "kubernetes_deployment_v1" "application" {
  metadata {
    name      = var.identity.name
    namespace = var.identity.namespace
  }

  lifecycle {
    ignore_changes = [
      metadata[0].annotations,
      metadata[0].labels,
    ]
  }

  spec {
    replicas = var.application_replicas

    selector {
      match_labels = local.application_labels
    }

    strategy {
      type = var.application_strategy

      dynamic "rolling_update" {
        for_each = var.application_strategy == "Recreate" ? [] : [1]
        content {
          max_unavailable = "0"
          max_surge       = "1"
        }
      }
    }

    template {
      metadata {
        labels = local.application_labels
        annotations = {
          "tack.goodkind.io/secret-versions" = jsonencode(var.application_secret_versions)
          "tack.goodkind.io/ledger-ca"       = sha256(var.application.ledger_ca_pem)
        }
      }

      spec {
        termination_grace_period_seconds = 45
        automount_service_account_token  = false

        dynamic "host_aliases" {
          for_each = var.application.ledger_hosts
          content {
            ip        = host_aliases.value
            hostnames = [host_aliases.key]
          }
        }

        init_container {
          name    = "foundationdb-cluster-file"
          image   = var.application.image
          command = ["/bin/cp", "/bootstrap/fdb.cluster", "/etc/foundationdb/fdb.cluster"]

          volume_mount {
            name       = "foundationdb-source"
            mount_path = "/bootstrap"
            read_only  = true
          }

          volume_mount {
            name       = "foundationdb"
            mount_path = "/etc/foundationdb"
          }
        }

        container {
          name  = "app"
          image = var.application.image
          args  = ["serve", "--execute", "--operator-service", "tack-app"]

          port {
            name           = "http"
            container_port = var.identity.port
          }

          env {
            name = "POD_NAME"
            value_from {
              field_ref {
                field_path = "metadata.name"
              }
            }
          }

          dynamic "env" {
            for_each = local.application_environment
            content {
              name  = env.key
              value = env.value
            }
          }

          resources {
            requests = {
              cpu    = "250m"
              memory = "256Mi"
            }
            limits = {
              cpu    = "1"
              memory = "1Gi"
            }
          }

          readiness_probe {
            http_get {
              path = "/healthz"
              port = "http"
            }
            timeout_seconds   = 3
            period_seconds    = 10
            failure_threshold = 3
          }

          startup_probe {
            tcp_socket {
              port = "http"
            }
            timeout_seconds   = 3
            period_seconds    = 5
            failure_threshold = 60
          }

          liveness_probe {
            tcp_socket {
              port = "http"
            }
            timeout_seconds   = 3
            period_seconds    = 10
            failure_threshold = 3
          }

          volume_mount {
            name       = "credentials"
            mount_path = "/run/secrets"
            read_only  = true
          }

          volume_mount {
            name       = "certificates"
            mount_path = "/etc/tack"
            read_only  = true
          }

          volume_mount {
            name       = "foundationdb"
            mount_path = "/etc/foundationdb"
          }

          volume_mount {
            name       = "logs"
            mount_path = "/var/log/tack"
          }
        }

        volume {
          name = "credentials"
          secret {
            secret_name  = kubernetes_secret_v1.application_secrets.metadata[0].name
            default_mode = "0400"

            dynamic "items" {
              for_each = local.application_credential_keys
              content {
                key  = items.value
                path = items.value
              }
            }
          }
        }

        volume {
          name = "certificates"
          projected {
            sources {
              secret {
                name = kubernetes_secret_v1.application_secrets.metadata[0].name
                items {
                  key  = "search-ca.crt"
                  path = "search-ca.crt"
                }
              }
            }
            sources {
              config_map {
                name = kubernetes_config_map_v1.application_config.metadata[0].name
                items {
                  key  = "ledger-ca.crt"
                  path = "ledger-certs/ca.crt"
                }
              }
            }
          }
        }

        volume {
          name = "foundationdb-source"
          secret {
            secret_name  = kubernetes_secret_v1.application_secrets.metadata[0].name
            default_mode = "0400"
            items {
              key  = "fdb.cluster"
              path = "fdb.cluster"
            }
          }
        }

        volume {
          name = "foundationdb"
          empty_dir {}
        }

        volume {
          name = "logs"
          empty_dir {}
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "application" {
  metadata {
    name      = var.identity.name
    namespace = var.identity.namespace
  }

  lifecycle {
    ignore_changes = [
      metadata[0].annotations,
      metadata[0].labels,
    ]
  }

  spec {
    type             = "ClusterIP"
    cluster_ip       = var.cluster_ip
    ip_family_policy = "SingleStack"
    ip_families      = ["IPv6"]
    selector         = local.application_labels

    port {
      name        = "http"
      port        = var.identity.port
      target_port = tostring(var.identity.port)
    }
  }
}

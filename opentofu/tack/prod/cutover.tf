# This file defines one-time Kubernetes resources that prepare and verify production TiDB cutover.

locals {
  mysql_client_image = "docker.io/library/mysql:8.4.13"
  operator_namespace = "0a6f7572-cafe-dead-beef-000000000004"
  operator_id        = uuidv5(local.operator_namespace, local.release.accountable)

  tidb_cutover_secret_data = {
    tidb_app_dsn             = ephemeral.onepassword_item.tidb_app_dsn.password
    tidb_audit_writer_dsn    = ephemeral.onepassword_item.tidb_audit_writer_dsn.password
    tidb_audit_publisher_dsn = ephemeral.onepassword_item.tidb_audit_publisher_dsn.password
    tidb_audit_reader_dsn    = ephemeral.onepassword_item.tidb_audit_reader_dsn.password
    tidb_audit_redactor_dsn  = ephemeral.onepassword_item.tidb_audit_redactor_dsn.password
    tidb_audit_operator_dsn  = ephemeral.onepassword_item.tidb_audit_operator_dsn.password
  }
}

resource "kubernetes_secret_v1" "tidb_cutover" {
  metadata {
    name      = "tack-tidb-cutover-secrets"
    namespace = local.tack_namespace
  }

  data_wo          = local.tidb_cutover_secret_data
  data_wo_revision = 1
}

resource "kubernetes_config_map_v1" "tidb_cutover_scripts" {
  metadata {
    name      = "tack-tidb-cutover-scripts"
    namespace = local.tack_namespace
  }

  data = {
    "tidb-migrate.sh"        = file("${path.module}/files/tidb-migrate.sh")
    "tidb-roles-and-pitr.sh" = file("${path.module}/files/tidb-roles-and-pitr.sh")
  }
}

resource "kubernetes_job_v1" "tidb_migrate" {
  metadata {
    name      = "tack-tidb-migrate"
    namespace = local.tack_namespace
  }

  spec {
    backoff_limit = 0

    template {
      metadata {}

      spec {
        restart_policy                  = "Never"
        automount_service_account_token = false

        init_container {
          name    = "foundationdb-cluster-file"
          image   = local.server_image
          command = ["/bin/cp", "/bootstrap/cluster-file", "/etc/foundationdb/fdb.cluster"]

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
          name    = "migrate"
          image   = local.server_image
          command = ["/bin/sh", "/scripts/tidb-migrate.sh"]

          env {
            name  = "DEPLOY_COMMIT"
            value = local.release.commit
          }

          env {
            name  = "OPERATOR_ID"
            value = local.operator_id
          }

          env {
            name  = "OPERATOR_EMAIL"
            value = local.release.accountable
          }

          volume_mount {
            name       = "foundationdb"
            mount_path = "/etc/foundationdb"
          }

          volume_mount {
            name       = "tidb-root"
            mount_path = "/run/tidb-root"
            read_only  = true
          }

          volume_mount {
            name       = "scripts"
            mount_path = "/scripts"
            read_only  = true
          }

          volume_mount {
            name       = "work"
            mount_path = "/work"
          }
        }

        volume {
          name = "foundationdb-source"

          secret {
            secret_name  = local.tack_app_secret_name
            default_mode = "0400"

            items {
              key  = "fdb.cluster"
              path = "cluster-file"
            }
          }
        }

        volume {
          name = "foundationdb"
          empty_dir {}
        }

        volume {
          name = "tidb-root"

          secret {
            secret_name  = "tack-tidb-init"
            default_mode = "0400"
          }
        }

        volume {
          name = "scripts"

          config_map {
            name = one(kubernetes_config_map_v1.tidb_cutover_scripts.metadata).name
          }
        }

        volume {
          name = "work"
          empty_dir {}
        }
      }
    }
  }

  wait_for_completion = true

  timeouts {
    create = "10m"
    update = "10m"
  }

  depends_on = [
    module.workloads,
    kubernetes_config_map_v1.tidb_cutover_scripts,
  ]
}

resource "kubernetes_job_v1" "tidb_roles" {
  metadata {
    name      = "tack-tidb-roles"
    namespace = local.tack_namespace
  }

  spec {
    backoff_limit = 0

    template {
      metadata {}

      spec {
        restart_policy                  = "Never"
        automount_service_account_token = false

        container {
          name    = "roles"
          image   = local.mysql_client_image
          command = ["/bin/sh", "/scripts/tidb-roles-and-pitr.sh"]

          volume_mount {
            name       = "tidb-root"
            mount_path = "/run/tidb-root"
            read_only  = true
          }

          volume_mount {
            name       = "tidb-dsns"
            mount_path = "/run/tidb-dsns"
            read_only  = true
          }

          volume_mount {
            name       = "scripts"
            mount_path = "/scripts"
            read_only  = true
          }
        }

        volume {
          name = "tidb-root"

          secret {
            secret_name  = "tack-tidb-init"
            default_mode = "0400"
          }
        }

        volume {
          name = "tidb-dsns"

          secret {
            secret_name  = one(kubernetes_secret_v1.tidb_cutover.metadata).name
            default_mode = "0400"
          }
        }

        volume {
          name = "scripts"

          config_map {
            name = one(kubernetes_config_map_v1.tidb_cutover_scripts.metadata).name
          }
        }
      }
    }
  }

  wait_for_completion = true

  timeouts {
    create = "10m"
    update = "10m"
  }

  depends_on = [
    kubernetes_job_v1.tidb_migrate,
    kubernetes_secret_v1.tidb_cutover,
  ]
}

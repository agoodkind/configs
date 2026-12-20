# This file defines production database inputs for module.workloads on K3s.

locals {
  storage_class_name = "local-path-retain"

  tack_tidb = {
    release_name           = "tack-tidb"
    chart_name             = "tack-tidb"
    fault_domain_label     = "kubernetes.io/hostname"
    tikv_storage           = "60Gi"
    backup_secret_name     = "tack-tidb-backup"
    backup_secret_revision = 1
    backup = {
      schedule  = "0 3 * * *"
      retention = "168h"
      endpoint  = "http://[${local.seaweedfs.address}]:8333"
      bucket    = "tack-backups"
      prefix    = "tack-prod/tidb"
      region    = "us-east-1"
    }
  }

  tack_tidb_backup_credentials = {
    access_key = ephemeral.onepassword_item.tack_tidb_prod_s3_access_key.password
    secret_key = ephemeral.onepassword_item.tack_tidb_prod_s3_secret_key.password
  }

  tack_tidb_restore = {
    release_name           = "tack-tidb-restore"
    chart_name             = "tack-tidb"
    fault_domain_label     = "kubernetes.io/hostname"
    pd_storage             = "5Gi"
    tikv_replicas          = 3
    tikv_storage           = "10Gi"
    tidb_replicas          = 2
    backup_secret_name     = "tack-tidb-backup"
    backup_secret_revision = 1
    endpoint               = "http://[${local.seaweedfs.address}]:8333"
    bucket                 = "tack-backups"
    region                 = "us-east-1"
    restore_name           = "tack-tidb-pitr-drill-2"
    source_cluster         = "tack-tidb"
    snapshot_prefix        = "tack-prod/tidb/snapshots/tack-tidb-pd.tack-2379-2026-12-20t03-00-16"
    log_prefix             = "tack-prod/tidb/logs/log-2026-12-14t05-59-51"
    restored_at            = "2026-12-20T03:27:24Z"
  }

  tack_kafka = {
    release_name = "tack-kafka"
    chart_name   = "tack-kafka"
    storage_size = "20Gi"
  }

  tack_foundationdb = {
    release_name    = "tack-foundationdb"
    chart_name      = "tack-foundationdb"
    redundancy_mode = "double"
    storage_size    = "10Gi"
    cpu_request     = "250m"
    memory_request  = "512Mi"
  }

  tack_opensearch = {
    release_name            = "tack-opensearch"
    chart_name              = "tack-opensearch"
    storage_size            = "40Gi"
    jvm                     = "-Xms2g -Xmx2g -XX:G1PeriodicGCInterval=5000 -Djava.net.preferIPv6Addresses=true"
    memory_request          = "4Gi"
    memory_limit            = "6Gi"
    runtime_secret_name     = "tack-opensearch-runtime"
    runtime_secret_revision = 1
  }

  tack_opensearch_runtime_password = ephemeral.onepassword_item.search_password.password
}

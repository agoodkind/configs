# This file defines production database inputs for module.workloads on K3s.

locals {
  storage_class_name = "local-path-retain"

  tack_tidb = {
    release_name              = "tack-tidb"
    chart_name                = "tack-tidb"
    fault_domain_label        = "kubernetes.io/hostname"
    pd_requests               = { cpu = "50m", memory = "256Mi" }
    pd_limits                 = { memory = "512Mi" }
    tikv_replicas             = 6
    tikv_storage              = "60Gi"
    tikv_memory_usage_limit   = "4GiB"
    tikv_block_cache_capacity = "2GiB"
    tikv_requests             = { cpu = "150m", memory = "2Gi" }
    tikv_limits               = { memory = "6Gi" }
    tidb_replicas             = 4
    tidb_requests             = { cpu = "100m", memory = "512Mi" }
    tidb_limits               = { memory = "2Gi" }
    backup_secret_name        = "tack-tidb-backup"
    backup_secret_revision    = 1
    backup = {
      schedule  = "0 3 * * *"
      retention = "168h"
      endpoint  = module.seaweedfs_contract.endpoint
      bucket    = module.seaweedfs_contract.bucket
      prefix    = "tack-prod/tidb"
      region    = module.seaweedfs_contract.region
    }
  }

  tack_tidb_backup_credentials = {
    access_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.tack_tidb_prod_s3_access_key.data.value))
    secret_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.tack_tidb_prod_s3_secret_key.data.value))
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
    backup = {
      enabled                 = true
      state                   = "Running"
      agent_count             = 2
      snapshot_period_seconds = 3600
      host                    = module.seaweedfs_contract.hostname
      account_name            = "@${module.seaweedfs_contract.hostname}:8333"
      bucket                  = module.seaweedfs_contract.bucket
      backup_name             = "tack-prod-k3s"
      url_parameters          = ["region=${module.seaweedfs_contract.region}", "secure_connection=0"]
      secret_name             = "tack-foundationdb-backup"
      secret_key              = "credentials"
      secret_revision         = 1
      cpu_request             = "100m"
      memory_request          = "256Mi"
    }
    retention = {
      enabled             = true
      suspend             = false
      schedule            = "0 4 * * *"
      backup_url          = "blobstore://@${module.seaweedfs_contract.hostname}:8333/tack-prod-k3s?bucket=${module.seaweedfs_contract.bucket}&region=${module.seaweedfs_contract.region}&secure_connection=0"
      delete_before_days  = 14
      min_restorable_days = 7
      cpu_request         = "100m"
      memory_request      = "256Mi"
    }
  }

  tack_foundationdb_backup_credentials = {
    access_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_access_key.data.value))
    secret_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_secret_key.data.value))
  }

  tack_opensearch = {
    release_name            = "tack-opensearch"
    chart_name              = "tack-opensearch"
    image                   = local.opensearch_image
    storage_size            = "40Gi"
    jvm                     = "-Xms2g -Xmx2g -XX:G1PeriodicGCInterval=5000 -Djava.net.preferIPv6Addresses=true"
    memory_request          = "4Gi"
    memory_limit            = "6Gi"
    runtime_secret_name     = "tack-opensearch-runtime"
    runtime_secret_revision = 1
  }

  tack_opensearch_runtime_password = trimspace(tostring(ephemeral.vault_kv_secret_v2.search_password.data.value))
}

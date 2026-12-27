# This file defines QA database inputs for module.workloads on K3s.

locals {
  storage_class_name = "local-path-retain"

  tack_tidb = {
    release_name              = "tack-tidb"
    chart_name                = "tack-tidb"
    fault_domain_label        = "kubernetes.io/hostname"
    pd_storage                = "5Gi"
    pd_requests               = { cpu = "50m", memory = "256Mi" }
    pd_limits                 = { memory = "512Mi" }
    tikv_replicas             = 3
    tikv_storage              = "20Gi"
    tikv_memory_usage_limit   = "1.5GiB"
    tikv_block_cache_capacity = "768MiB"
    tikv_requests             = { cpu = "100m", memory = "1Gi" }
    tikv_limits               = { memory = "2Gi" }
    tidb_replicas             = 1
    tidb_requests             = { cpu = "100m", memory = "512Mi" }
    tidb_limits               = { memory = "1536Mi" }
    backup_secret_name        = "tack-tidb-backup"
    backup_secret_revision    = 1
    backup = {
      schedule  = ""
      retention = "72h"
      endpoint  = module.seaweedfs_contract.endpoint
      bucket    = module.seaweedfs_contract.bucket
      prefix    = "tack-qa/tidb"
      region    = module.seaweedfs_contract.region
    }
  }

  tack_tidb_backup_credentials = {
    access_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.tack_tidb_qa_s3_access_key.data.value))
    secret_key = trimspace(tostring(ephemeral.vault_kv_secret_v2.tack_tidb_qa_s3_secret_key.data.value))
  }

  tack_kafka = {
    release_name = "tack-kafka"
    chart_name   = "tack-kafka"
    storage_size = "10Gi"
  }

  tack_foundationdb = {
    release_name    = "tack-foundationdb"
    chart_name      = "tack-foundationdb"
    redundancy_mode = "single"
    storage_size    = "10Gi"
    cpu_request     = "100m"
    memory_request  = "512Mi"
  }

  tack_opensearch = {
    release_name            = "tack-opensearch"
    chart_name              = "tack-opensearch"
    image                   = local.opensearch_image
    storage_size            = "20Gi"
    jvm                     = "-Xms1g -Xmx1g -XX:G1PeriodicGCInterval=5000 -Djava.net.preferIPv6Addresses=true"
    memory_request          = "2Gi"
    memory_limit            = "3Gi"
    runtime_secret_name     = "tack-opensearch-runtime"
    runtime_secret_revision = 1
  }

  tack_opensearch_runtime_password = trimspace(tostring(ephemeral.vault_kv_secret_v2.search_password.data.value))
}

# This file defines Helm releases and backup secrets that Tack workspaces deploy.

resource "kubernetes_secret_v1" "tidb_backup" {
  for_each = local.tidb_backup_secrets

  metadata {
    name      = each.value.name
    namespace = var.namespace
  }

  data_wo = {
    access_key = var.tidb_backup_credentials.access_key
    secret_key = var.tidb_backup_credentials.secret_key
  }
  data_wo_revision = each.value.revision
}

resource "helm_release" "tidb" {
  for_each = local.tidb_releases

  name       = each.value.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = each.value.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      storageClass     = var.storage_class
      faultDomainLabel = each.value.fault_domain_label
      pd = {
        storage  = each.value.pd_storage
        requests = each.value.pd_requests
        limits   = each.value.pd_limits
      }
      tikv = {
        replicas           = each.value.tikv_replicas
        storage            = each.value.tikv_storage
        memoryUsageLimit   = each.value.tikv_memory_usage_limit
        blockCacheCapacity = each.value.tikv_block_cache_capacity
        requests           = each.value.tikv_requests
        limits             = each.value.tikv_limits
      }
      tidb = {
        replicas = each.value.tidb_replicas
        requests = each.value.tidb_requests
        limits   = each.value.tidb_limits
      }
      backup = {
        schedule   = each.value.backup.schedule
        retention  = each.value.backup.retention
        endpoint   = each.value.backup.endpoint
        bucket     = each.value.backup.bucket
        prefix     = each.value.backup.prefix
        region     = each.value.backup.region
        secretName = each.value.backup_secret_name
      }
    })
  ]

  depends_on = [kubernetes_secret_v1.tidb_backup]
}

resource "helm_release" "tidb_restore" {
  for_each = local.tidb_restore_releases

  name       = each.value.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = each.value.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      storageClass     = var.storage_class
      faultDomainLabel = each.value.fault_domain_label
      pd = {
        storage  = each.value.pd_storage
        requests = each.value.pd_requests
        limits   = each.value.pd_limits
      }
      tikv = {
        replicas           = each.value.tikv_replicas
        storage            = each.value.tikv_storage
        memoryUsageLimit   = each.value.tikv_memory_usage_limit
        blockCacheCapacity = each.value.tikv_block_cache_capacity
        requests           = each.value.tikv_requests
        limits             = each.value.tikv_limits
      }
      tidb = {
        replicas = each.value.tidb_replicas
        requests = each.value.tidb_requests
        limits   = each.value.tidb_limits
      }
      backup = {
        endpoint   = each.value.endpoint
        bucket     = each.value.bucket
        region     = each.value.region
        secretName = each.value.backup_secret_name
      }
      restore = {
        name           = each.value.restore_name
        sourceCluster  = each.value.source_cluster
        snapshotPrefix = each.value.snapshot_prefix
        logPrefix      = each.value.log_prefix
        restoredAt     = each.value.restored_at
      }
    })
  ]

  depends_on = [kubernetes_secret_v1.tidb_backup]
}

resource "helm_release" "kafka" {
  for_each = local.kafka_releases

  name       = each.value.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = each.value.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      storage = {
        class = var.storage_class
        size  = each.value.storage_size
      }
    })
  ]
}

resource "kubernetes_secret_v1" "foundationdb_backup" {
  for_each = local.foundationdb_backup_secrets

  metadata {
    name      = each.value.secret_name
    namespace = var.namespace
  }

  data_wo = {
    (each.value.secret_key) = jsonencode({
      accounts = {
        "@${each.value.host}" = {
          api_key = var.foundationdb_backup_credentials.access_key
          secret  = var.foundationdb_backup_credentials.secret_key
        }
      }
    })
  }
  data_wo_revision = each.value.secret_revision
}

resource "helm_release" "foundationdb" {
  for_each = local.foundationdb_releases

  name       = each.value.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = each.value.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      redundancyMode = each.value.redundancy_mode
      storage = {
        class = var.storage_class
        size  = each.value.storage_size
      }
      resources = {
        requests = {
          cpu    = each.value.cpu_request
          memory = each.value.memory_request
        }
      }
      backup = {
        enabled               = each.value.backup.enabled
        state                 = each.value.backup.state
        agentCount            = each.value.backup.agent_count
        snapshotPeriodSeconds = each.value.backup.snapshot_period_seconds
        blobStoreConfiguration = {
          accountName   = each.value.backup.account_name
          bucket        = each.value.backup.bucket
          backupName    = each.value.backup.backup_name
          urlParameters = each.value.backup.url_parameters
        }
        credentials = {
          secretName = each.value.backup.secret_name
          key        = each.value.backup.secret_key
        }
        resources = {
          requests = {
            cpu    = each.value.backup.cpu_request
            memory = each.value.backup.memory_request
          }
        }
      }
      retention = {
        enabled           = each.value.retention.enabled
        suspend           = each.value.retention.suspend
        schedule          = each.value.retention.schedule
        backupURL         = each.value.retention.backup_url
        deleteBeforeDays  = each.value.retention.delete_before_days
        minRestorableDays = each.value.retention.min_restorable_days
        resources = {
          requests = {
            cpu    = each.value.retention.cpu_request
            memory = each.value.retention.memory_request
          }
        }
      }
    })
  ]

  depends_on = [kubernetes_secret_v1.foundationdb_backup]
}

resource "helm_release" "seaweedfs_backup" {
  for_each = local.seaweedfs_backup_releases

  name       = each.value.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = each.value.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      sourceFiler     = each.value.source_filer
      sourcePath      = each.value.source_path
      destinationGrpc = each.value.destination_grpc
      destinationPath = each.value.destination_path
      initialSnapshot = each.value.initial_snapshot
      securitySecret  = each.value.security_secret
    })
  ]
}

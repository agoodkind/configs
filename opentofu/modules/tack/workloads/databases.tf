# This file defines Kubernetes secrets and Helm releases for TiDB, Kafka, FoundationDB, and SeaweedFS backup services that Tack deployment workspaces run alongside Tack.

resource "kubernetes_secret_v1" "tidb_backup" {
  count = var.tidb != null ? 1 : 0

  metadata {
    name      = var.tidb.backup_secret_name
    namespace = var.namespace
  }

  data_wo = var.tidb_backup_credentials != null ? {
    access_key = var.tidb_backup_credentials.access_key
    secret_key = var.tidb_backup_credentials.secret_key
  } : null
  data_wo_revision = var.tidb.backup_secret_revision
}

resource "helm_release" "tidb" {
  count = var.tidb != null ? 1 : 0

  name       = var.tidb.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = var.tidb.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      storageClass     = var.storage_class
      faultDomainLabel = var.tidb.fault_domain_label
      pd = {
        storage = var.tidb.pd_storage
      }
      tikv = {
        replicas = var.tidb.tikv_replicas
        storage  = var.tidb.tikv_storage
      }
      tidb = {
        replicas = var.tidb.tidb_replicas
      }
      backup = {
        schedule   = var.tidb.backup.schedule
        retention  = var.tidb.backup.retention
        endpoint   = var.tidb.backup.endpoint
        bucket     = var.tidb.backup.bucket
        prefix     = var.tidb.backup.prefix
        region     = var.tidb.backup.region
        secretName = var.tidb.backup_secret_name
      }
    })
  ]

  depends_on = [kubernetes_secret_v1.tidb_backup]
}

resource "helm_release" "tidb_restore" {
  count = var.tidb_restore != null ? 1 : 0

  name       = var.tidb_restore.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = var.tidb_restore.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      storageClass     = var.storage_class
      faultDomainLabel = var.tidb_restore.fault_domain_label
      pd = {
        storage = var.tidb_restore.pd_storage
      }
      tikv = {
        replicas = var.tidb_restore.tikv_replicas
        storage  = var.tidb_restore.tikv_storage
      }
      tidb = {
        replicas = var.tidb_restore.tidb_replicas
      }
      backup = {
        endpoint   = var.tidb_restore.endpoint
        bucket     = var.tidb_restore.bucket
        region     = var.tidb_restore.region
        secretName = var.tidb_restore.backup_secret_name
      }
      restore = {
        name           = var.tidb_restore.restore_name
        sourceCluster  = var.tidb_restore.source_cluster
        snapshotPrefix = var.tidb_restore.snapshot_prefix
        logPrefix      = var.tidb_restore.log_prefix
        restoredAt     = var.tidb_restore.restored_at
      }
    })
  ]

  depends_on = [kubernetes_secret_v1.tidb_backup]
}

resource "helm_release" "kafka" {
  count = var.kafka != null ? 1 : 0

  name       = var.kafka.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = var.kafka.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      storage = {
        class = var.storage_class
        size  = var.kafka.storage_size
      }
    })
  ]
}

resource "helm_release" "foundationdb" {
  count = var.foundationdb != null ? 1 : 0

  name       = var.foundationdb.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = var.foundationdb.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      redundancyMode = var.foundationdb.redundancy_mode
      storage = {
        class = var.storage_class
        size  = var.foundationdb.storage_size
      }
      resources = {
        requests = {
          cpu    = var.foundationdb.cpu_request
          memory = var.foundationdb.memory_request
        }
      }
    })
  ]
}

resource "helm_release" "seaweedfs_backup" {
  count = var.seaweedfs_backup != null ? 1 : 0

  name       = var.seaweedfs_backup.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = var.seaweedfs_backup.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      sourceFiler     = var.seaweedfs_backup.source_filer
      sourcePath      = var.seaweedfs_backup.source_path
      destinationGrpc = var.seaweedfs_backup.destination_grpc
      destinationPath = var.seaweedfs_backup.destination_path
      initialSnapshot = var.seaweedfs_backup.initial_snapshot
      securitySecret  = var.seaweedfs_backup.security_secret
    })
  ]
}

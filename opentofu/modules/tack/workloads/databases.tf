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
        storage = each.value.pd_storage
      }
      tikv = {
        replicas = each.value.tikv_replicas
        storage  = each.value.tikv_storage
      }
      tidb = {
        replicas = each.value.tidb_replicas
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
        storage = each.value.pd_storage
      }
      tikv = {
        replicas = each.value.tikv_replicas
        storage  = each.value.tikv_storage
      }
      tidb = {
        replicas = each.value.tidb_replicas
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
    })
  ]
}

resource "kubernetes_secret_v1" "opensearch_runtime" {
  for_each = local.opensearch_runtime_secrets

  metadata {
    name      = each.value.name
    namespace = var.namespace
  }

  data_wo = {
    (local.opensearch_secret_key) = var.opensearch_runtime_password
  }
  data_wo_revision = each.value.revision
}

resource "helm_release" "opensearch" {
  for_each = local.opensearch_releases

  name       = each.value.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = each.value.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      clusterName = each.value.release_name
      version     = each.value.version
      replicas    = each.value.replicas
      storage = {
        class = var.storage_class
        size  = each.value.storage_size
      }
      jvm = each.value.jvm
      resources = {
        requests = {
          cpu    = each.value.cpu_request
          memory = each.value.memory_request
        }
        limits = {
          cpu    = each.value.cpu_limit
          memory = each.value.memory_limit
        }
      }
      runtimeUser = {
        name           = each.value.runtime_user
        passwordSecret = each.value.runtime_secret_name
        passwordKey    = local.opensearch_secret_key
      }
    })
  ]

  depends_on = [kubernetes_secret_v1.opensearch_runtime]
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

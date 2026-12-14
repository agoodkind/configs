# This file defines Kubernetes Secret and Helm release resources that tack/prod uses to deploy TiDB, Kafka, and FoundationDB on Collingwood K3s.

locals {
  storage_class_name          = "local-path-retain"
  tidb_chart_name             = "tack-tidb"
  tidb_release_name           = "tack-tidb"
  tidb_fault_domain_label     = "kubernetes.io/hostname"
  tidb_tikv_storage           = "60Gi"
  tidb_backup_schedule        = "0 3 * * *"
  tidb_backup_retention       = "168h"
  tidb_backup_endpoint        = "http://[${local.seaweedfs.address}]:8333"
  tidb_backup_bucket          = "tack-backups"
  tidb_backup_prefix          = "tack-prod/tidb"
  tidb_backup_region          = "us-east-1"
  tidb_backup_secret_name     = "tack-tidb-backup"
  tidb_backup_secret_revision = 1
  kafka_chart_name            = "tack-kafka"
  kafka_release_name          = "tack-kafka"
  kafka_storage_size          = "20Gi"
  fdb_chart_name              = "tack-foundationdb"
  fdb_release_name            = "tack-foundationdb"
  fdb_redundancy_mode         = "double"
  fdb_storage_size            = "10Gi"
  fdb_cpu_request             = "250m"
  fdb_memory_request          = "512Mi"
}

resource "kubernetes_secret_v1" "tack_tidb_backup" {
  metadata {
    name      = local.tidb_backup_secret_name
    namespace = local.tack_namespace
  }

  data_wo = {
    access_key = ephemeral.onepassword_item.tack_tidb_prod_s3_access_key.password
    secret_key = ephemeral.onepassword_item.tack_tidb_prod_s3_secret_key.password
  }
  data_wo_revision = local.tidb_backup_secret_revision
}

resource "helm_release" "tack_tidb" {
  name       = local.tidb_release_name
  namespace  = local.tack_namespace
  repository = local.tack_chart_repository
  chart      = local.tidb_chart_name
  version    = local.tack_chart_version
  atomic     = true
  wait       = true

  set = [
    {
      name  = "storageClass"
      value = local.storage_class_name
    },
    {
      name  = "faultDomainLabel"
      value = local.tidb_fault_domain_label
    },
    {
      name  = "tikv.storage"
      value = local.tidb_tikv_storage
    },
    {
      name  = "backup.schedule"
      value = local.tidb_backup_schedule
    },
    {
      name  = "backup.retention"
      value = local.tidb_backup_retention
    },
    {
      name  = "backup.endpoint"
      value = local.tidb_backup_endpoint
    },
    {
      name  = "backup.bucket"
      value = local.tidb_backup_bucket
    },
    {
      name  = "backup.prefix"
      value = local.tidb_backup_prefix
    },
    {
      name  = "backup.region"
      value = local.tidb_backup_region
    },
    {
      name  = "backup.secretName"
      value = local.tidb_backup_secret_name
    },
  ]

  depends_on = [kubernetes_secret_v1.tack_tidb_backup]
}

resource "helm_release" "tack_kafka" {
  name       = local.kafka_release_name
  namespace  = local.tack_namespace
  repository = local.tack_chart_repository
  chart      = local.kafka_chart_name
  version    = local.tack_chart_version
  atomic     = true
  wait       = true

  set = [
    {
      name  = "storage.class"
      value = local.storage_class_name
    },
    {
      name  = "storage.size"
      value = local.kafka_storage_size
    },
  ]
}

resource "helm_release" "tack_foundationdb" {
  name       = local.fdb_release_name
  namespace  = local.tack_namespace
  repository = local.tack_chart_repository
  chart      = local.fdb_chart_name
  version    = local.tack_chart_version
  atomic     = true
  wait       = true

  set = [
    {
      name  = "redundancyMode"
      value = local.fdb_redundancy_mode
    },
    {
      name  = "storage.class"
      value = local.storage_class_name
    },
    {
      name  = "storage.size"
      value = local.fdb_storage_size
    },
    {
      name  = "resources.requests.cpu"
      value = local.fdb_cpu_request
    },
    {
      name  = "resources.requests.memory"
      value = local.fdb_memory_request
    },
  ]
}

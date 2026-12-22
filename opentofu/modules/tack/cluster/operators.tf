# This file defines StorageClass, FoundationDB backup secret, and Helm operator releases that Tack cluster workspaces deploy for Tack database workloads.

locals {
  tack_chart_repository      = "oci://ghcr.io/agoodkind"
  strimzi_chart_repository   = "oci://quay.io/strimzi-helm"
  strimzi_chart_name         = "strimzi-kafka-operator"
  strimzi_chart_version      = "1.4.0"
  fdb_operator_chart_name    = "foundationdb-operator"
  fdb_operator_chart_version = "2.36.0-sha.d27d5667446b04e2c94f7d6618fe2c58e39c1fd9"
  fdb_engine_version         = "7.4.8"
  fdb_backup_values_key      = "backup"
  fdb_backup_enabled         = true
  fdb_operator_base_values = {
    engineVersion = local.fdb_engine_version
  }
  tidb_operator_chart_name             = "tidb-operator"
  tidb_operator_chart_version          = "1.6.6-sha.d27d5667446b04e2c94f7d6618fe2c58e39c1fd9"
  opensearch_operator_chart_repository = "https://opensearch-project.github.io/opensearch-k8s-operator"
  opensearch_operator_chart_name       = "opensearch-operator"
  opensearch_operator_chart_version    = "3.0.14"
  storage_class_name                   = "local-path-retain"
  storage_provisioner                  = "rancher.io/local-path"
  operator_helm_timeout                = 900
}

resource "kubernetes_storage_class_v1" "local_path_retain" {
  metadata {
    name = local.storage_class_name
  }

  storage_provisioner = local.storage_provisioner
  reclaim_policy      = "Retain"
  volume_binding_mode = "WaitForFirstConsumer"
}

resource "helm_release" "strimzi_kafka_operator" {
  name       = "strimzi-kafka-operator"
  namespace  = one(kubernetes_namespace_v1.tack.metadata).name
  repository = local.strimzi_chart_repository
  chart      = local.strimzi_chart_name
  version    = local.strimzi_chart_version
  atomic     = true
  wait       = true
  timeout    = local.operator_helm_timeout
}

resource "kubernetes_secret_v1" "foundationdb_operator_backup" {
  for_each = local.fdb_backup_secrets

  metadata {
    name      = each.value.secret_name
    namespace = one(kubernetes_namespace_v1.tack.metadata).name
  }

  data_wo = {
    (each.value.secret_key) = jsonencode({
      accounts = {
        "@${each.value.host}" = {
          api_key = var.fdb_backup_credentials.access_key
          secret  = var.fdb_backup_credentials.secret_key
        }
      }
    })
  }
  data_wo_revision = each.value.secret_revision
}

resource "helm_release" "foundationdb_operator" {
  name       = "foundationdb-operator"
  namespace  = one(kubernetes_namespace_v1.tack.metadata).name
  repository = local.tack_chart_repository
  chart      = local.fdb_operator_chart_name
  version    = local.fdb_operator_chart_version
  atomic     = true
  wait       = true
  timeout    = local.operator_helm_timeout

  values = [
    yamlencode(local.fdb_operator_helm_values),
  ]

  depends_on = [kubernetes_secret_v1.foundationdb_operator_backup]
}

resource "helm_release" "tidb_operator" {
  name       = "tidb-operator"
  namespace  = one(kubernetes_namespace_v1.tack.metadata).name
  repository = local.tack_chart_repository
  chart      = local.tidb_operator_chart_name
  version    = local.tidb_operator_chart_version
  atomic     = true
  wait       = true
  timeout    = local.operator_helm_timeout
}

resource "helm_release" "opensearch_operator" {
  name       = "opensearch-operator"
  namespace  = one(kubernetes_namespace_v1.tack.metadata).name
  repository = local.opensearch_operator_chart_repository
  chart      = local.opensearch_operator_chart_name
  version    = local.opensearch_operator_chart_version
  atomic     = true
  wait       = true
  timeout    = local.operator_helm_timeout

  values = [
    yamlencode({
      installCRDs = true
      legacyAPI = {
        enabled = false
      }
      webhook = {
        enabled = false
      }
      manager = {
        watchNamespace = one(kubernetes_namespace_v1.tack.metadata).name
      }
    }),
  ]
}

# This file defines StorageClass and Helm operator releases that kubernetes/tack-prod/collingwood deploys for Collingwood production Tack database workloads.

locals {
  ghcr_registry_url           = "oci://ghcr.io"
  tack_chart_repository       = "oci://ghcr.io/agoodkind"
  strimzi_chart_repository    = "oci://quay.io/strimzi-helm"
  strimzi_chart_name          = "strimzi-kafka-operator"
  strimzi_chart_version       = "1.3.1"
  fdb_operator_chart_name     = "foundationdb-operator"
  fdb_operator_chart_version  = "2.36.0-sha.d27d5667446b04e2c94f7d6618fe2c58e39c1fd9"
  fdb_engine_version          = "7.4.6"
  tidb_operator_chart_name    = "tidb-operator"
  tidb_operator_chart_version = "1.6.6-sha.d27d5667446b04e2c94f7d6618fe2c58e39c1fd9"
  storage_class_name          = "local-path-retain"
  storage_provisioner         = "rancher.io/local-path"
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
  namespace  = kubernetes_namespace_v1.tack.metadata[0].name
  repository = local.strimzi_chart_repository
  chart      = local.strimzi_chart_name
  version    = local.strimzi_chart_version
  atomic     = true
  wait       = true
}

resource "helm_release" "foundationdb_operator" {
  name       = "foundationdb-operator"
  namespace  = kubernetes_namespace_v1.tack.metadata[0].name
  repository = local.tack_chart_repository
  chart      = local.fdb_operator_chart_name
  version    = local.fdb_operator_chart_version
  atomic     = true
  wait       = true

  values = [
    templatefile("${path.module}/files/foundationdb-operator-values.yaml.tftpl", {
      engine_version = local.fdb_engine_version
    })
  ]
}

resource "helm_release" "tidb_operator" {
  name       = "tidb-operator"
  namespace  = kubernetes_namespace_v1.tack.metadata[0].name
  repository = local.tack_chart_repository
  chart      = local.tidb_operator_chart_name
  version    = local.tidb_operator_chart_version
  atomic     = true
  wait       = true
}

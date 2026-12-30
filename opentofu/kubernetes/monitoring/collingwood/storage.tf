# This file defines a Retain local-path StorageClass that kubernetes/monitoring/collingwood exposes for ClickHouse, Keeper, MongoDB, Grafana, Prometheus, and Alertmanager volumes.

locals {
  retain_storage_class_name = "local-path-retain"
  local_path_provisioner_id = "rancher.io/local-path"
  retain_reclaim_policy     = "Retain"
  wait_for_first_consumer   = "WaitForFirstConsumer"
}

resource "kubernetes_storage_class_v1" "local_path_retain" {
  metadata {
    name = local.retain_storage_class_name
  }

  storage_provisioner = local.local_path_provisioner_id
  reclaim_policy      = local.retain_reclaim_policy
  volume_binding_mode = local.wait_for_first_consumer

  depends_on = [module.k3s]
}

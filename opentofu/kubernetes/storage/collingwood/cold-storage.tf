# This file defines Retain StorageClasses and a local-path-provisioner Helm release that kubernetes/storage/collingwood exposes for SSD metadata and HDD bulk volumes.

locals {
  cold_provisioner_chart_repository = "oci://ghcr.io/rancher/local-path-provisioner/charts"
  cold_provisioner_chart_name       = "local-path-provisioner"
  cold_provisioner_chart_version    = "0.0.39"
  cold_provisioner_namespace        = "kube-system"
  cold_provisioner_name             = "local-path-provisioner-cold"
  cold_provisioner_id               = "rancher.io/local-path-cold"
  cold_config_map_name              = "local-path-cold-config"
  cold_storage_class_name           = "local-path-cold-retain"
  cold_node_path_default_node       = "DEFAULT_PATH_FOR_NON_LISTED_NODES"
  cold_node_path                    = "/var/lib/rancher/k3s/cold"
  cold_helm_timeout                 = 300
  warm_storage_class_name           = "local-path-retain"
  warm_provisioner_id               = "rancher.io/local-path"
}

resource "kubernetes_storage_class_v1" "local_path_retain" {
  metadata {
    name = local.warm_storage_class_name
  }

  storage_provisioner = local.warm_provisioner_id
  reclaim_policy      = "Retain"
  volume_binding_mode = "WaitForFirstConsumer"

  depends_on = [module.k3s]
}

resource "helm_release" "local_path_cold" {
  name       = local.cold_provisioner_name
  namespace  = local.cold_provisioner_namespace
  repository = local.cold_provisioner_chart_repository
  chart      = local.cold_provisioner_chart_name
  version    = local.cold_provisioner_chart_version
  atomic     = true
  wait       = true
  timeout    = local.cold_helm_timeout

  values = [
    yamlencode({
      fullnameOverride = local.cold_provisioner_name
      configmap = {
        name = local.cold_config_map_name
      }
      storageClass = {
        create            = true
        provisionerName   = local.cold_provisioner_id
        defaultClass      = false
        name              = local.cold_storage_class_name
        reclaimPolicy     = "Retain"
        volumeBindingMode = "WaitForFirstConsumer"
        allowedTopologies = [
          {
            matchLabelExpressions = [
              {
                key    = local.topology_zone_label
                values = [local.r640_host.name]
              },
            ]
          },
        ]
      }
      nodePathMap = [
        {
          node  = local.cold_node_path_default_node
          paths = [local.cold_node_path]
        },
      ]
    }),
  ]

  depends_on = [
    module.k3s,
    kubernetes_labels.node_topology,
  ]
}

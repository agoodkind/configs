# This file defines an isolated local-path provisioner and StorageClass that kubernetes/tack-prod/collingwood exposes for NVMe hot-tier volumes on r640 workers.

locals {
  nvme_provisioner_namespace = "kube-system"
  nvme_provisioner_name      = "local-path-provisioner-nvme"
  nvme_provisioner_id        = "rancher.io/local-path-nvme"
  nvme_provisioner_image     = "docker.io/rancher/local-path-provisioner:v0.0.38"
  nvme_config_map_name       = "local-path-nvme-config"
  nvme_storage_class_name    = "local-path-nvme-retain"
  nvme_provisioner_labels = {
    app = local.nvme_provisioner_name
  }
}

resource "kubernetes_service_account_v1" "local_path_nvme" {
  metadata {
    name      = local.nvme_provisioner_name
    namespace = local.nvme_provisioner_namespace
  }

  depends_on = [module.k3s]
}

resource "kubernetes_cluster_role_v1" "local_path_nvme" {
  metadata {
    name = local.nvme_provisioner_name
  }

  rule {
    api_groups = [""]
    resources  = ["nodes"]
    verbs      = ["get", "list", "watch"]
  }

  rule {
    api_groups = [""]
    resources  = ["persistentvolumes", "persistentvolumeclaims", "configmaps"]
    verbs      = ["get", "list", "watch", "create", "patch", "update", "delete"]
  }

  rule {
    api_groups = [""]
    resources  = ["pods"]
    verbs      = ["get", "list", "watch", "create", "delete"]
  }

  rule {
    api_groups = [""]
    resources  = ["events"]
    verbs      = ["create", "patch"]
  }

  rule {
    api_groups = ["storage.k8s.io"]
    resources  = ["storageclasses"]
    verbs      = ["get", "list", "watch"]
  }

  depends_on = [module.k3s]
}

resource "kubernetes_cluster_role_binding_v1" "local_path_nvme" {
  metadata {
    name = local.nvme_provisioner_name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = one(kubernetes_cluster_role_v1.local_path_nvme.metadata).name
  }

  subject {
    kind      = "ServiceAccount"
    name      = one(kubernetes_service_account_v1.local_path_nvme.metadata).name
    namespace = local.nvme_provisioner_namespace
  }
}

resource "kubernetes_config_map_v1" "local_path_nvme" {
  metadata {
    name      = local.nvme_config_map_name
    namespace = local.nvme_provisioner_namespace
  }

  data = {
    "config.json"    = file("${path.module}/nvme-provisioner/config.json")
    "helperPod.yaml" = file("${path.module}/nvme-provisioner/helperPod.yaml")
    "setup"          = file("${path.module}/nvme-provisioner/setup")
    "teardown"       = file("${path.module}/nvme-provisioner/teardown")
  }

  depends_on = [module.k3s]
}

resource "kubernetes_deployment_v1" "local_path_nvme" {
  metadata {
    name      = local.nvme_provisioner_name
    namespace = local.nvme_provisioner_namespace
    labels    = local.nvme_provisioner_labels
  }

  spec {
    replicas = 1

    selector {
      match_labels = local.nvme_provisioner_labels
    }

    template {
      metadata {
        labels = local.nvme_provisioner_labels
      }

      spec {
        service_account_name = one(kubernetes_service_account_v1.local_path_nvme.metadata).name

        container {
          name              = local.nvme_provisioner_name
          image             = local.nvme_provisioner_image
          image_pull_policy = "IfNotPresent"
          command = [
            "local-path-provisioner",
            "--debug",
            "start",
            "--config",
            "/etc/config/config.json",
            "--provisioner-name",
            local.nvme_provisioner_id,
            "--configmap-name",
            local.nvme_config_map_name,
            "--service-account-name",
            local.nvme_provisioner_name,
          ]

          env {
            name = "POD_NAMESPACE"
            value_from {
              field_ref {
                field_path = "metadata.namespace"
              }
            }
          }

          env {
            name  = "CONFIG_MOUNT_PATH"
            value = "/etc/config"
          }

          volume_mount {
            name       = "config-volume"
            mount_path = "/etc/config/"
          }
        }

        volume {
          name = "config-volume"
          config_map {
            name = one(kubernetes_config_map_v1.local_path_nvme.metadata).name
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_cluster_role_binding_v1.local_path_nvme,
    kubernetes_config_map_v1.local_path_nvme,
  ]
}

resource "kubernetes_storage_class_v1" "local_path_nvme_retain" {
  metadata {
    name = local.nvme_storage_class_name
  }

  storage_provisioner = local.nvme_provisioner_id
  reclaim_policy      = "Retain"
  volume_binding_mode = "WaitForFirstConsumer"

  allowed_topologies {
    match_label_expressions {
      key    = local.topology_zone_label
      values = [local.r640_host.name]
    }
  }

  depends_on = [
    kubernetes_deployment_v1.local_path_nvme,
    kubernetes_labels.node_topology,
  ]
}

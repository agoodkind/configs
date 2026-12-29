# This file defines a local-path provisioner and Retain StorageClasses that kubernetes/storage/collingwood exposes for SSD metadata and HDD bulk volumes.

locals {
  cold_provisioner_namespace = "kube-system"
  cold_provisioner_name      = "local-path-provisioner-cold"
  cold_provisioner_id        = "rancher.io/local-path-cold"
  cold_provisioner_image     = "docker.io/rancher/local-path-provisioner:v0.0.39"
  cold_config_map_name       = "local-path-cold-config"
  cold_storage_class_name    = "local-path-cold-retain"
  warm_storage_class_name    = "local-path-retain"
  warm_provisioner_id        = "rancher.io/local-path"
  cold_provisioner_labels = {
    app = local.cold_provisioner_name
  }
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

resource "kubernetes_service_account_v1" "local_path_cold" {
  metadata {
    name      = local.cold_provisioner_name
    namespace = local.cold_provisioner_namespace
  }

  depends_on = [module.k3s]
}

resource "kubernetes_cluster_role_v1" "local_path_cold" {
  metadata {
    name = local.cold_provisioner_name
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

resource "kubernetes_cluster_role_binding_v1" "local_path_cold" {
  metadata {
    name = local.cold_provisioner_name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = one(kubernetes_cluster_role_v1.local_path_cold.metadata).name
  }

  subject {
    kind      = "ServiceAccount"
    name      = one(kubernetes_service_account_v1.local_path_cold.metadata).name
    namespace = local.cold_provisioner_namespace
  }
}

resource "kubernetes_config_map_v1" "local_path_cold" {
  metadata {
    name      = local.cold_config_map_name
    namespace = local.cold_provisioner_namespace
  }

  data = {
    "config.json"    = file("${path.module}/files/cold-provisioner/config.json")
    "helperPod.yaml" = file("${path.module}/files/cold-provisioner/helperPod.yaml")
    "setup"          = file("${path.module}/files/cold-provisioner/setup.sh")
    "teardown"       = file("${path.module}/files/cold-provisioner/teardown.sh")
  }

  depends_on = [module.k3s]
}

resource "kubernetes_deployment_v1" "local_path_cold" {
  metadata {
    name      = local.cold_provisioner_name
    namespace = local.cold_provisioner_namespace
    labels    = local.cold_provisioner_labels
  }

  spec {
    replicas = 1

    selector {
      match_labels = local.cold_provisioner_labels
    }

    template {
      metadata {
        labels = local.cold_provisioner_labels
      }

      spec {
        service_account_name = one(kubernetes_service_account_v1.local_path_cold.metadata).name

        container {
          name              = local.cold_provisioner_name
          image             = local.cold_provisioner_image
          image_pull_policy = "IfNotPresent"
          command = [
            "local-path-provisioner",
            "--debug",
            "start",
            "--config",
            "/etc/config/config.json",
            "--provisioner-name",
            local.cold_provisioner_id,
            "--configmap-name",
            local.cold_config_map_name,
            "--service-account-name",
            local.cold_provisioner_name,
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
            name = one(kubernetes_config_map_v1.local_path_cold.metadata).name
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_cluster_role_binding_v1.local_path_cold,
    kubernetes_config_map_v1.local_path_cold,
  ]
}

resource "kubernetes_storage_class_v1" "local_path_cold_retain" {
  metadata {
    name = local.cold_storage_class_name
  }

  storage_provisioner = local.cold_provisioner_id
  reclaim_policy      = "Retain"
  volume_binding_mode = "WaitForFirstConsumer"

  allowed_topologies {
    match_label_expressions {
      key    = local.topology_zone_label
      values = [local.r640_host.name]
    }
  }

  depends_on = [
    kubernetes_deployment_v1.local_path_cold,
    kubernetes_labels.node_topology,
  ]
}

# This file defines SeaweedFS S3 credentials, Helm release, and dual-stack LoadBalancer service that seaweedfs/collingwood deploys into Collingwood storage K3s.

locals {
  seaweedfs_chart_repository = "https://seaweedfs.github.io/seaweedfs/helm"
  seaweedfs_chart_name       = "seaweedfs"
  seaweedfs_chart_version    = "4.59.0"
  seaweedfs_namespace        = "seaweedfs"
  seaweedfs_release_name     = "seaweedfs"
  seaweedfs_helm_timeout     = 600
  s3_config_secret_name      = "seaweedfs-s3-config"
  s3_config_secret_key       = "seaweedfs_s3_config"
  k8s_s3_config_version      = 1
  seaweedfs_s3_lb_name       = "seaweedfs-s3-lb"
  seaweedfs_s3_port          = 8333
  seaweedfs_ip_bind          = "::"
  seaweedfs_warm_class       = "local-path-retain"
  seaweedfs_cold_class       = "local-path-cold-retain"
  seaweedfs_master_tolerations = [
    {
      key      = "storage.goodkind.io/role"
      operator = "Equal"
      value    = "quorum"
      effect   = "NoSchedule"
    },
  ]
  seaweedfs_r640_node_selector = {
    "topology.kubernetes.io/zone" = "r640"
  }
  seaweedfs_s3_selector = {
    "app.kubernetes.io/name"      = "seaweedfs"
    "app.kubernetes.io/instance"  = "seaweedfs"
    "app.kubernetes.io/component" = "s3"
  }
}

resource "kubernetes_secret_v1" "s3_config" {
  metadata {
    name      = local.s3_config_secret_name
    namespace = local.seaweedfs_namespace
  }

  data_wo = {
    (local.s3_config_secret_key) = local.s3_config_json
  }
  data_wo_revision = local.k8s_s3_config_version
}

resource "helm_release" "seaweedfs" {
  name       = local.seaweedfs_release_name
  namespace  = local.seaweedfs_namespace
  repository = local.seaweedfs_chart_repository
  chart      = local.seaweedfs_chart_name
  version    = local.seaweedfs_chart_version
  atomic     = true
  wait       = true
  timeout    = local.seaweedfs_helm_timeout

  values = [
    yamlencode({
      global = {
        seaweedfs = {
          createClusterRole = false
        }
      }
      master = {
        replicas    = 3
        ipBind      = local.seaweedfs_ip_bind
        tolerations = local.seaweedfs_master_tolerations_yaml
        data = {
          type         = "persistentVolumeClaim"
          storageClass = local.seaweedfs_warm_class
          size         = "2Gi"
        }
        logs = {
          type = ""
        }
      }
      volume = {
        replicas     = 2
        ipBind       = local.seaweedfs_ip_bind
        nodeSelector = local.seaweedfs_r640_node_selector_yaml
        dataDirs = [
          {
            name         = "data1"
            type         = "persistentVolumeClaim"
            storageClass = local.seaweedfs_cold_class
            size         = "7000Gi"
            maxVolumes   = 0
          },
        ]
        resizeHook = {
          enabled = false
        }
      }
      filer = {
        replicas     = 1
        ipBind       = local.seaweedfs_ip_bind
        nodeSelector = local.seaweedfs_r640_node_selector_yaml
        data = {
          type         = "persistentVolumeClaim"
          storageClass = local.seaweedfs_warm_class
          size         = "20Gi"
        }
        logs = {
          type = ""
        }
        extraEnvironmentVars = {
          WEED_LEVELDB2_ENABLED = "true"
          WEED_LEVELDB2_DIR     = "/data/filerldb2"
        }
      }
      s3 = {
        enabled              = true
        replicas             = 2
        bindAddress          = local.seaweedfs_ip_bind
        nodeSelector         = local.seaweedfs_r640_node_selector_yaml
        lancePort            = 0
        enableAuth           = true
        existingConfigSecret = local.s3_config_secret_name
        logs = {
          type = ""
        }
        podAnnotations = {
          "s3-config-version" = local.k8s_s3_config_version_string
        }
        createBuckets = [
          { name = "tack-backups" },
          { name = "tack-audit-archive" },
        ]
      }
    }),
  ]

  depends_on = [kubernetes_secret_v1.s3_config]
}

resource "kubernetes_service_v1" "s3_lb" {
  metadata {
    name      = local.seaweedfs_s3_lb_name
    namespace = local.seaweedfs_namespace
  }

  spec {
    type             = "LoadBalancer"
    ip_family_policy = "PreferDualStack"
    ip_families      = ["IPv6", "IPv4"]
    selector         = local.seaweedfs_s3_selector

    port {
      name        = "s3"
      port        = local.seaweedfs_s3_port
      target_port = local.seaweedfs_s3_port
      protocol    = "TCP"
    }
  }

  depends_on = [helm_release.seaweedfs]
}

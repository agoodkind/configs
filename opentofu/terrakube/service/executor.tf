# This file defines ConfigMap, Service, and Deployment resources that terrakube/service uses to run Terrakube executor pods with graceful job draining.

locals {
  executor_pool_name                      = "terrakube-executor-pool"
  executor_pool_config_name               = "terrakube-executor-pool-config"
  executor_pool_secret_name               = "terrakube-executor-secrets"
  executor_pool_mesh_secret_name          = "cloudflare-mesh"
  executor_pool_image                     = "ghcr.io/agoodkind/tofu-workflows-terrakube-executor:latest"
  executor_pool_replicas                  = 2
  executor_pool_port                      = 8090
  executor_pool_url                       = "http://${local.executor_pool_name}:${local.executor_pool_port}"
  executor_pool_termination_grace_seconds = 1800
  executor_pool_progress_deadline_seconds = 1800
  executor_pool_fs_group                  = 1000
  executor_pool_cpu_request               = "500m"
  executor_pool_memory_request            = "1Gi"
  executor_pool_readiness_path            = "/actuator/health/readiness"
  executor_pool_liveness_path             = "/actuator/health/liveness"
  executor_pool_api_service_url           = "http://terrakube-api-service:8080"
  executor_pool_terraform_releases_url    = "https://releases.hashicorp.com/terraform/index.json"
  executor_pool_max_job_duration_minutes  = "360"
  executor_pool_tools_repository          = "https://github.com/terrakube-io/terrakube-extensions"
  executor_pool_tools_branch              = "main"
  executor_pool_redis_hostname            = "terrakube-valkey"
  executor_pool_redis_port                = "6379"
  executor_pool_state_type                = "AwsTerraformStateImpl"
  executor_pool_output_type               = "AwsTerraformOutputImpl"

  executor_pool_config_data = {
    AwsEndpoint                    = ""
    AwsTerraformOutputBucketName   = local.storage_bucket
    AwsTerraformOutputRegion       = local.storage_region
    AwsTerraformStateBucketName    = local.storage_bucket
    AwsTerraformStateRegion        = local.storage_region
    AzBuilderApiUrl                = local.executor_pool_api_service_url
    CustomTerraformReleasesUrl     = local.executor_pool_terraform_releases_url
    ExecutorFlagBatch              = "false"
    ExecutorFlagDisableAcknowledge = "false"
    ExecutorJobMaxDurationMinutes  = local.executor_pool_max_job_duration_minutes
    TerraformOutputType            = local.executor_pool_output_type
    TerraformStateHttpBackend      = "true"
    TerraformStateType             = local.executor_pool_state_type
    TerrakubeApiUrl                = "https://${local.api_hostname}"
    TerrakubeEnableSecurity        = "true"
    TerrakubeRedisHostname         = local.executor_pool_redis_hostname
    TerrakubeRedisPort             = local.executor_pool_redis_port
    TerrakubeRegistryDomain        = local.registry_hostname
    TerrakubeToolsBranch           = local.executor_pool_tools_branch
    TerrakubeToolsRepository       = local.executor_pool_tools_repository
  }

  executor_pool_revision = sha256(jsonencode(local.executor_pool_config_data))
}

resource "kubernetes_config_map_v1" "executor" {
  metadata {
    name      = local.executor_pool_config_name
    namespace = local.namespace
  }

  data = local.executor_pool_config_data
}

resource "kubernetes_service_v1" "executor" {
  metadata {
    name      = local.executor_pool_name
    namespace = local.namespace
  }

  spec {
    selector = {
      app = local.executor_pool_name
    }

    port {
      name        = "http"
      port        = local.executor_pool_port
      target_port = local.executor_pool_port
    }
  }
}

resource "kubernetes_deployment_v1" "executor" {
  metadata {
    name      = local.executor_pool_name
    namespace = local.namespace
  }

  spec {
    replicas                  = local.executor_pool_replicas
    progress_deadline_seconds = local.executor_pool_progress_deadline_seconds

    strategy {
      type = "RollingUpdate"

      rolling_update {
        max_surge       = "1"
        max_unavailable = "0"
      }
    }

    selector {
      match_labels = {
        app = local.executor_pool_name
      }
    }

    template {
      metadata {
        labels = {
          app = local.executor_pool_name
        }
        annotations = {
          "terrakube.goodkind.io/executor-revision"  = local.executor_pool_revision
          "terrakube.goodkind.io/credential-version" = local.secret_revision
        }
      }

      spec {
        automount_service_account_token  = false
        termination_grace_period_seconds = local.executor_pool_termination_grace_seconds

        node_selector = {
          (local.executor_worker.key) = local.executor_worker.value
        }

        toleration {
          key      = local.executor_worker.key
          operator = "Equal"
          value    = local.executor_worker.value
          effect   = local.executor_worker.effect
        }

        security_context {
          fs_group = local.executor_pool_fs_group
        }

        # Remove this cloudflare-mesh sidecar after redesigning the network and replacing Beryl AX.
        init_container {
          name           = "cloudflare-mesh"
          image          = local.cloudflare_mesh_image
          restart_policy = "Always"

          env {
            name = "MESH_NODE_TOKEN"
            value_from {
              secret_key_ref {
                name = local.executor_pool_mesh_secret_name
                key  = "MESH_NODE_TOKEN"
              }
            }
          }

          env {
            name  = "SRCNAT_ENABLED"
            value = "true"
          }

          security_context {
            capabilities {
              add = ["NET_ADMIN", "NET_RAW"]
            }
          }

          startup_probe {
            exec {
              command = ["warp-cli", "--accept-tos", "vnet", local.cloudflare_mesh_vnet_id]
            }
            initial_delay_seconds = 2
            period_seconds        = 2
            failure_threshold     = 30
          }

          volume_mount {
            name       = "tun"
            mount_path = "/dev/net/tun"
          }

          volume_mount {
            name       = "mesh-data"
            mount_path = "/var/lib/cloudflare-warp"
          }
        }

        container {
          name              = "terrakube-executor"
          image             = local.executor_pool_image
          image_pull_policy = "Always"

          port {
            name           = "http"
            container_port = local.executor_pool_port
          }

          resources {
            requests = {
              cpu    = local.executor_pool_cpu_request
              memory = local.executor_pool_memory_request
            }
          }

          env {
            name  = "AwsEndpoint"
            value = local.storage_endpoint
          }

          env {
            name  = "AwsEndpointRegion"
            value = local.storage_region
          }

          env {
            name  = "JAVA_TOOL_OPTIONS"
            value = local.java_tool_options
          }

          env_from {
            config_map_ref {
              name = one(kubernetes_config_map_v1.executor.metadata).name
            }
          }

          env_from {
            secret_ref {
              name = local.executor_pool_secret_name
            }
          }

          startup_probe {
            http_get {
              path = local.executor_pool_readiness_path
              port = local.executor_pool_port
            }
            failure_threshold = 30
            period_seconds    = 5
          }

          liveness_probe {
            http_get {
              path = local.executor_pool_liveness_path
              port = local.executor_pool_port
            }
            period_seconds = 10
          }

          readiness_probe {
            http_get {
              path = local.executor_pool_readiness_path
              port = local.executor_pool_port
            }
            period_seconds    = 2
            failure_threshold = 1
          }
        }

        volume {
          name = "tun"
          host_path {
            path = "/dev/net/tun"
            type = "CharDevice"
          }
        }

        volume {
          name = "mesh-data"
          empty_dir {}
        }
      }
    }
  }

  depends_on = [
    kubernetes_secret_v1.terrakube,
    kubernetes_config_map_v1.executor,
    kubernetes_service_v1.executor,
  ]
}

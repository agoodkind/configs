# This file defines PostgreSQL, Dex, nginx proxy, and Helm release resources that terrakube/service deploys inside namespace terrakube.

locals {
  k8s_api_endpoint     = "https://control-k8s.vmnet.collingwood.goodkind.io:6443"
  cluster_dns_address  = "fd42:696e:6672:200::a"
  namespace            = "terrakube"
  release_name         = "terrakube"
  chart_repo           = "https://terrakube-io.github.io/terrakube-helm-chart"
  chart_name           = "terrakube"
  chart_version        = "4.7.21"
  terrakube_version    = "2.35.0-beta.7"
  chart_skip_crds      = true
  chart_wait           = false
  api_hostname         = module.terrakube_contracts.api_hostname
  dashboard_hostname   = module.terrakube_contracts.dashboard_hostname
  hooks_hostname       = module.terrakube_contracts.hooks_hostname
  registry_hostname    = module.terrakube_contracts.registry_hostname
  api_url              = "https://${local.api_hostname}"
  dashboard_url        = "https://${local.dashboard_hostname}"
  registry_url         = "https://${local.registry_hostname}"
  dex_issuer           = "${local.dashboard_url}/dex"
  dex_client_id        = "terrakube"
  login_ports          = [10000, 10001]
  state_backend        = jsondecode(file("${path.root}/../../modules/contracts/state-backend.json"))
  storage_endpoint     = local.state_backend.endpoints.s3
  storage_region       = "us-east-1"
  storage_bucket       = local.state_backend.bucket
  java_tool_options    = "-XX:MaxDirectMemorySize=128M -Djava.net.preferIPv6Addresses=true"
  postgres_storage_gib = "10Gi"
  local_storage_class  = "local-path"

  api_service_account_name                   = "terrakube-api"
  ephemeral_executor_config_map_name         = "terrakube-ephemeral-executor-config"
  ephemeral_backoff_limit                    = "0"
  ephemeral_ttl_seconds_after_finished       = "15"
  ephemeral_termination_grace_period_seconds = "60"
  executor_api_service_url                   = "http://terrakube-api-service:8080"
  executor_job_max_duration_minutes          = "360"
  executor_tools_repository                  = "https://github.com/terrakube-io/terrakube-extensions"
  executor_tools_branch                      = "main"
  valkey_hostname                            = "${local.release_name}-valkey"
  valkey_port                                = "6379"
  terraform_releases_url                     = "https://releases.hashicorp.com/terraform/index.json"

  database = {
    service  = "terrakube-postgres"
    port     = 5432
    name     = "terrakube"
    user     = "terrakube"
    admin    = "postgres"
    loopback = "127.0.0.1"
  }

  images = {
    postgres    = "docker.io/library/postgres:19.0-bookworm@sha256:4883da92f5782327992f60b6ce96c4f20040c73bad8486cf8c40f9ed4c0b578b"
    dex         = "ghcr.io/dexidp/dex:v2.46.1@sha256:65b72ca0f4b0bf6d4ada84ec21da8851782563404ac7b8f926923d27ceced9ab"
    nginx       = "docker.io/library/nginx:1.31.11-alpine@sha256:25a0ee122bb000ec1286aa01f6dd34c8e01fb1a2c730e723398c513093cdc2c8"
    valkey      = "docker.io/valkey/valkey:9.2.2@sha256:4f4df4329a2987d49cc51196136f523cbba2f8bd331cca23a7d85ca058e2d28d"
    cloudflared = "docker.io/cloudflare/cloudflared:2026.12.2@sha256:1984c699f48667554b8249e4f4953bf3d217ec20a9f6974a3770fb79712087e4"
  }

  valkey_tag = trimprefix(local.images.valkey, "docker.io/valkey/valkey:")

  chart_values = trimspace(templatefile("${path.module}/files/values.yaml.tftpl", {
    terrakube_version                          = local.terrakube_version
    mcp_secret_name                            = local.mcp_secret_name
    mcp_revision                               = local.mcp_revision
    api_hostname                               = local.api_hostname
    dashboard_hostname                         = local.dashboard_hostname
    registry_hostname                          = local.registry_hostname
    issuer                                     = local.dex_issuer
    dex_client_id                              = local.dex_client_id
    admin_group                                = local.admin_group
    database                                   = local.database
    storage_endpoint                           = local.storage_endpoint
    storage_region                             = local.storage_region
    storage_bucket                             = local.storage_bucket
    java_tool_options                          = local.java_tool_options
    secret_revision                            = local.secret_revision
    valkey_tag                                 = local.valkey_tag
    api_service_account_name                   = local.api_service_account_name
    ephemeral_executor_config_map_name         = local.ephemeral_executor_config_map_name
    ephemeral_backoff_limit                    = local.ephemeral_backoff_limit
    ephemeral_ttl_seconds_after_finished       = local.ephemeral_ttl_seconds_after_finished
    ephemeral_termination_grace_period_seconds = local.ephemeral_termination_grace_period_seconds
  }))

  api_origin              = "http://terrakube-api-service.${local.namespace}.svc.cluster.local:8080"
  registry_origin         = "http://terrakube-registry-service.${local.namespace}.svc.cluster.local:8075"
  dex_origin              = "http://terrakube-dex.${local.namespace}.svc.cluster.local:5556"
  ui_origin               = "http://terrakube-ui-service.${local.namespace}.svc.cluster.local:8080"
  api_route_match_pattern = "~ ^/(access-token|admin/v1|api|app|callback|context|graphql|importer|logs|migrate|notification|oauth|pat|policy|proxy|registry/v1|remote|terraform/index\\.json|tfoutput|tfstate|tofu|v3/api-docs|vcs|version|\\.well-known)(/|$)"
  api_route_match         = local.api_route_match_pattern
  terraform_route_match   = "/terraform/"

  proxy_servers = [
    {
      name      = "dashboard"
      port      = 8080
      hostname  = local.dashboard_hostname
      discovery = false
      routes = [
        { match = "~ ^/dex(/|$)", origin = local.dex_origin },
      ]
      default_origin = local.ui_origin
    },
    {
      name      = "hooks"
      port      = 8081
      hostname  = local.hooks_hostname
      discovery = false
      routes = [
        { match = "~ ^/webhook/v1/", origin = local.api_origin },
      ]
      default_origin = null
    },
    {
      name      = "api"
      port      = 8082
      hostname  = local.api_hostname
      discovery = true
      routes = [
        { match = local.api_route_match, origin = local.api_origin },
      ]
      default_origin = null
    },
    {
      name      = "registry"
      port      = 8083
      hostname  = local.registry_hostname
      discovery = true
      routes = [
        { match = "/registry/v1/", origin = local.api_origin },
        { match = local.terraform_route_match, origin = local.registry_origin },
      ]
      default_origin = null
    },
  ]

  raw_proxy_config = templatefile("${path.module}/files/nginx.conf.tftpl", {
    dns        = local.cluster_dns_address
    api_origin = local.api_origin
    servers    = local.proxy_servers
  })

  raw_discovery = templatefile("${path.module}/files/terraform.json.tftpl", {
    registry_url  = local.registry_url
    dex_issuer    = local.dex_issuer
    dex_client_id = local.dex_client_id
    login_ports   = local.login_ports
    tfe_v2_path   = "/remote/tfe/v2/"
  })

  discovery      = jsonencode(jsondecode(local.raw_discovery))
  proxy_revision = sha256(jsonencode([local.raw_proxy_config, local.raw_discovery]))

  init_sql = trimspace(templatefile("${path.module}/files/database.sql.tftpl", {
    database = local.database
  }))
}

resource "kubernetes_config_map_v1" "postgres_init" {
  metadata {
    name      = "terrakube-postgres-init"
    namespace = local.namespace
  }

  data = {
    "terrakube.sql" = "${local.init_sql}\n"
  }
}

resource "kubernetes_service_v1" "postgres" {
  metadata {
    name      = local.database.service
    namespace = local.namespace
  }

  spec {
    selector = {
      app = local.database.service
    }

    port {
      name = "postgres"
      port = local.database.port
    }
  }
}

resource "kubernetes_stateful_set_v1" "postgres" {
  metadata {
    name      = local.database.service
    namespace = local.namespace
  }

  spec {
    service_name = local.database.service
    replicas     = 1

    selector {
      match_labels = {
        app = local.database.service
      }
    }

    template {
      metadata {
        labels = {
          app = local.database.service
        }
      }

      spec {
        automount_service_account_token = false

        container {
          name  = "postgres"
          image = local.images.postgres

          port {
            name           = "postgres"
            container_port = local.database.port
          }

          env {
            name  = "POSTGRES_DB"
            value = local.database.name
          }

          env {
            name  = "POSTGRES_USER"
            value = local.database.admin
          }

          env {
            name = "POSTGRES_PASSWORD"
            value_from {
              secret_key_ref {
                name = local.database.service
                key  = "admin-password"
              }
            }
          }

          env {
            name = "TERRAKUBE_POSTGRES_PASSWORD"
            value_from {
              secret_key_ref {
                name = local.database.service
                key  = "app-password"
              }
            }
          }

          env {
            name  = "PGDATA"
            value = "/var/lib/postgresql/pgdata"
          }

          readiness_probe {
            exec {
              command = ["pg_isready", "-h", local.database.loopback, "-U", local.database.admin, "-d", local.database.admin]
            }
          }

          volume_mount {
            name       = "init"
            mount_path = "/docker-entrypoint-initdb.d"
            read_only  = true
          }

          volume_mount {
            name       = "data"
            mount_path = "/var/lib/postgresql"
          }
        }

        volume {
          name = "init"
          config_map {
            name = one(kubernetes_config_map_v1.postgres_init.metadata).name
          }
        }
      }
    }

    volume_claim_template {
      metadata {
        name = "data"
      }

      spec {
        storage_class_name = local.local_storage_class
        access_modes       = ["ReadWriteOnce"]

        resources {
          requests = {
            storage = local.postgres_storage_gib
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_secret_v1.terrakube,
    kubernetes_config_map_v1.postgres_init,
    kubernetes_service_v1.postgres,
  ]
}

resource "kubernetes_service_v1" "dex" {
  metadata {
    name      = "terrakube-dex"
    namespace = local.namespace
  }

  spec {
    selector = {
      app = "terrakube-dex"
    }

    port {
      name = "http"
      port = 5556
    }
  }
}

resource "kubernetes_deployment_v1" "dex" {
  metadata {
    name      = "terrakube-dex"
    namespace = local.namespace
  }

  spec {
    replicas = 1

    strategy {
      type = "Recreate"
    }

    selector {
      match_labels = {
        app = "terrakube-dex"
      }
    }

    template {
      metadata {
        labels = {
          app = "terrakube-dex"
        }
        annotations = {
          "terrakube.goodkind.io/credential-version" = local.secret_revision
        }
      }

      spec {
        automount_service_account_token = false

        container {
          name  = "dex"
          image = local.images.dex
          args  = ["dex", "serve", "/etc/dex/config.yaml"]

          port {
            name           = "http"
            container_port = 5556
          }

          port {
            name           = "telemetry"
            container_port = 5558
          }

          readiness_probe {
            http_get {
              path = "/healthz/ready"
              port = "telemetry"
            }
          }

          volume_mount {
            name       = "config"
            mount_path = "/etc/dex"
            read_only  = true
          }
        }

        volume {
          name = "config"
          secret {
            secret_name = "terrakube-dex"
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_secret_v1.terrakube,
    kubernetes_service_v1.dex,
  ]
}

resource "kubernetes_config_map_v1" "proxy" {
  metadata {
    name      = "terrakube-proxy"
    namespace = local.namespace
  }

  data = {
    "nginx.conf"     = local.raw_proxy_config
    "terraform.json" = "${local.discovery}\n"
  }
}

resource "kubernetes_service_v1" "proxy" {
  metadata {
    name      = "terrakube-proxy"
    namespace = local.namespace
  }

  spec {
    selector = {
      app = "terrakube-proxy"
    }

    dynamic "port" {
      for_each = local.proxy_servers
      content {
        name        = port.value.name
        port        = port.value.port
        target_port = port.value.port
      }
    }
  }
}

resource "kubernetes_deployment_v1" "proxy" {
  metadata {
    name      = "terrakube-proxy"
    namespace = local.namespace
  }

  spec {
    replicas = 1

    strategy {
      type = "Recreate"
    }

    selector {
      match_labels = {
        app = "terrakube-proxy"
      }
    }

    template {
      metadata {
        labels = {
          app = "terrakube-proxy"
        }
        annotations = {
          "terrakube.goodkind.io/proxy-revision"     = local.proxy_revision
          "terrakube.goodkind.io/credential-version" = local.secret_revision
        }
      }

      spec {
        automount_service_account_token = false

        container {
          name    = "nginx"
          image   = local.images.nginx
          command = ["nginx", "-g", "daemon off;", "-c", "/etc/nginx/terrakube/nginx.conf"]

          dynamic "port" {
            for_each = local.proxy_servers
            content {
              name           = port.value.name
              container_port = port.value.port
            }
          }

          readiness_probe {
            http_get {
              path = "/healthz"
              port = "dashboard"
            }
          }

          volume_mount {
            name       = "proxy"
            mount_path = "/etc/nginx/terrakube"
            read_only  = true
          }
        }

        volume {
          name = "proxy"
          config_map {
            name = one(kubernetes_config_map_v1.proxy.metadata).name
          }
        }
      }
    }
  }

  depends_on = [
    kubernetes_config_map_v1.proxy,
    kubernetes_service_v1.proxy,
  ]
}

# Terrakube retries admission when Kubernetes rejects a Job for exceeding quota.
resource "kubernetes_resource_quota_v1" "executor_jobs" {
  metadata {
    name      = "executor-jobs"
    namespace = local.namespace
  }

  spec {
    hard = {
      "count/jobs.batch" = "4"
    }
  }
}

resource "kubernetes_config_map_v1" "ephemeral_executor_config" {
  metadata {
    name      = local.ephemeral_executor_config_map_name
    namespace = local.namespace
  }

  data = {
    AzBuilderApiUrl                = local.executor_api_service_url
    BPL_JVM_HEAD_ROOM              = "50"
    ExecutorFlagBatch              = "false"
    ExecutorFlagDisableAcknowledge = "false"
    ExecutorJobMaxDurationMinutes  = local.executor_job_max_duration_minutes
    TerrakubeToolsRepository       = local.executor_tools_repository
    TerrakubeToolsBranch           = local.executor_tools_branch
    TerrakubeEnableSecurity        = "true"
    TerrakubeRegistryDomain        = local.registry_hostname
    TerrakubeApiUrl                = local.api_url
    TerrakubeRedisPort             = local.valkey_port
    TerrakubeRedisHostname         = local.valkey_hostname
    TerraformStateType             = "AwsTerraformStateImpl"
    AwsTerraformStateBucketName    = local.storage_bucket
    AwsTerraformStateRegion        = local.storage_region
    TerraformOutputType            = "AwsTerraformOutputImpl"
    AwsTerraformOutputBucketName   = local.storage_bucket
    AwsTerraformOutputRegion       = local.storage_region
    AwsEndpoint                    = local.storage_endpoint
    AwsEndpointRegion              = local.storage_region
    CustomTerraformReleasesUrl     = local.terraform_releases_url
    TerraformStateHttpBackend      = "false"
    JAVA_TOOL_OPTIONS              = local.java_tool_options
  }
}

resource "helm_release" "terrakube" {
  name       = local.release_name
  namespace  = local.namespace
  repository = local.chart_repo
  chart      = local.chart_name
  version    = local.chart_version
  skip_crds  = local.chart_skip_crds
  wait       = local.chart_wait
  values     = [local.chart_values]

  depends_on = [
    kubernetes_secret_v1.terrakube,
    kubernetes_config_map_v1.ephemeral_executor_config,
    kubernetes_secret_v1.mcp,
    kubernetes_stateful_set_v1.postgres,
    kubernetes_deployment_v1.dex,
    kubernetes_deployment_v1.proxy,
  ]
}

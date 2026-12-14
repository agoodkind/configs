# This file defines Kubernetes secrets, ledger certificate configuration, and Helm release resources that Tack deployment workspaces use to run Tack services.

locals {
  ledger_ca_annotations = var.application.ledger_ca != null ? {
    "tack.goodkind.io/ledger-ca" = sha256(var.application.ledger_ca.pem)
  } : {}

  app_pod_annotations = merge(
    {
      "tack.goodkind.io/secret-versions" = var.application.app.secret_versions_json
    },
    local.ledger_ca_annotations,
  )

  consumer_pod_annotations = merge(
    var.application.consumer.secret_versions_json != "" ? {
      "tack.goodkind.io/secret-versions" = var.application.consumer.secret_versions_json
    } : {},
    local.ledger_ca_annotations,
  )
}

resource "kubernetes_secret_v1" "app_secrets" {
  metadata {
    name      = var.application.app.secret_name
    namespace = var.namespace
  }

  data_wo          = var.app_secret_data
  data_wo_revision = var.application.app.secret_revision
}

resource "kubernetes_secret_v1" "consumer_secrets" {
  count = var.application.consumer.enabled && var.application.consumer.secret_name != "" && var.application.consumer.secret_name != var.application.app.secret_name ? 1 : 0

  metadata {
    name      = var.application.consumer.secret_name
    namespace = var.namespace
  }

  data_wo          = var.consumer_secret_data
  data_wo_revision = var.application.consumer.secret_revision
}

resource "kubernetes_secret_v1" "migration_secrets" {
  count = var.application.migrations_enabled && var.application.migrations != null && var.application.migrations.secret_name != var.application.app.secret_name ? 1 : 0

  metadata {
    name      = var.application.migrations.secret_name
    namespace = var.namespace
  }

  data_wo          = var.migration_secret_data
  data_wo_revision = var.application.migrations.secret_revision
}

resource "kubernetes_secret_v1" "role_secrets" {
  count = var.application.migrations_enabled && var.application.migrations != null && var.application.migrations.initialize_roles ? 1 : 0

  metadata {
    name      = var.application.migrations.role_secret_name
    namespace = var.namespace
  }

  data_wo          = var.role_secret_data
  data_wo_revision = var.application.migrations.role_secret_revision
}

resource "kubernetes_secret_v1" "seed_secrets" {
  count = var.application.migrations_enabled && var.application.migrations != null && var.application.migrations.seed ? 1 : 0

  metadata {
    name      = var.application.migrations.seed_secret_name
    namespace = var.namespace
  }

  data_wo          = var.seed_secret_data
  data_wo_revision = var.application.migrations.seed_secret_revision
}

resource "kubernetes_config_map_v1" "ledger_ca" {
  count = var.application.ledger_ca != null ? 1 : 0

  metadata {
    name      = var.application.ledger_ca.config_map_name
    namespace = var.namespace
  }

  data = {
    (var.application.ledger_ca.key) = var.application.ledger_ca.pem
  }
}

resource "helm_release" "tack" {
  name       = var.application.release_name
  namespace  = var.namespace
  repository = var.chart_repository
  chart      = var.application.chart_name
  version    = var.chart_version
  atomic     = true
  wait       = true

  values = [
    yamlencode({
      workloadsEnabled  = var.application.workloads_enabled
      migrationsEnabled = var.application.migrations_enabled
      images = {
        server   = var.application.server_image
        consumer = var.application.consumer_image
      }
      foundationdb = {
        configMap = var.application.foundationdb.config_map
        secret    = var.application.foundationdb.secret
        key       = var.application.foundationdb.key
      }
      ledgerCa = var.application.ledger_ca != null ? {
        configMap = var.application.ledger_ca.config_map_name
        key       = var.application.ledger_ca.key
        } : {
        configMap = ""
        key       = "ca.crt"
      }
      hostAliases    = var.application.host_aliases
      environment    = var.application.environment
      sqlBackend     = var.application.sql_backend
      kafkaBootstrap = var.application.kafka_bootstrap
      auditTopic     = var.application.audit_topic
      settings       = var.application.settings
      app = {
        enabled        = var.application.app.enabled
        replicas       = var.application.app.replicas
        identity       = var.application.app.identity
        secret         = var.application.app.secret_name
        podAnnotations = local.app_pod_annotations
        settings       = var.application.app.settings
        resources      = var.application.app.resources
      }
      consumer = {
        enabled        = var.application.consumer.enabled
        replicas       = var.application.consumer.replicas
        secret         = var.application.consumer.secret_name
        podAnnotations = local.consumer_pod_annotations
        settings       = var.application.consumer.settings
        resources      = var.application.consumer.resources
      }
      migrations = var.application.migrations != null ? {
        identity        = var.application.migrations.identity
        secret          = var.application.migrations.secret_name
        initializeRoles = var.application.migrations.initialize_roles
        roleSecret      = var.application.migrations.role_secret_name
        seed            = var.application.migrations.seed
        seedSecret      = var.application.migrations.seed_secret_name
        seedSettings    = var.application.migrations.seed_settings
        settings        = var.application.migrations.settings
        resources       = var.application.migrations.resources
        } : {
        identity        = ""
        secret          = ""
        initializeRoles = false
        roleSecret      = ""
        seed            = false
        seedSecret      = ""
        seedSettings    = {}
        settings        = {}
        resources = {
          requests = {}
          limits   = {}
        }
      }
    })
  ]

  depends_on = [
    kubernetes_secret_v1.app_secrets,
    kubernetes_secret_v1.consumer_secrets,
    kubernetes_secret_v1.migration_secrets,
    kubernetes_secret_v1.role_secrets,
    kubernetes_secret_v1.seed_secrets,
    kubernetes_config_map_v1.ledger_ca,
  ]
}

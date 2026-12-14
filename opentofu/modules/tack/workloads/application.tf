# This file defines Kubernetes secrets, ledger certificate configuration, and Helm release resources that Tack deployment workspaces use to run Tack services.

resource "kubernetes_secret_v1" "app_secrets" {
  metadata {
    name      = var.application.app.secret_name
    namespace = var.namespace
  }

  data_wo          = var.app_secret_data
  data_wo_revision = var.application.app.secret_revision
}

resource "kubernetes_secret_v1" "consumer_secrets" {
  for_each = local.consumer_secrets

  metadata {
    name      = each.value.secret_name
    namespace = var.namespace
  }

  data_wo          = var.consumer_secret_data
  data_wo_revision = each.value.secret_revision
}

resource "kubernetes_secret_v1" "migration_secrets" {
  for_each = local.migration_secrets

  metadata {
    name      = each.value.secret_name
    namespace = var.namespace
  }

  data_wo          = var.migration_secret_data
  data_wo_revision = each.value.secret_revision
}

resource "kubernetes_secret_v1" "role_secrets" {
  for_each = local.role_secrets

  metadata {
    name      = each.value.role_secret_name
    namespace = var.namespace
  }

  data_wo          = var.role_secret_data
  data_wo_revision = each.value.role_secret_revision
}

resource "kubernetes_secret_v1" "seed_secrets" {
  for_each = local.seed_secrets

  metadata {
    name      = each.value.seed_secret_name
    namespace = var.namespace
  }

  data_wo          = var.seed_secret_data
  data_wo_revision = each.value.seed_secret_revision
}

resource "kubernetes_config_map_v1" "ledger_ca" {
  for_each = local.ledger_ca_config_maps

  metadata {
    name      = each.value.config_map_name
    namespace = var.namespace
  }

  data = {
    (each.value.key) = each.value.pem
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
      ledgerCa = {
        configMap = var.application.ledger_ca.config_map_name
        key       = var.application.ledger_ca.key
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
      migrations = {
        identity        = var.application.migrations.identity
        secret          = var.application.migrations.secret_name
        initializeRoles = var.application.migrations.initialize_roles
        roleSecret      = var.application.migrations.role_secret_name
        seed            = var.application.migrations.seed
        seedSecret      = var.application.migrations.seed_secret_name
        seedSettings    = var.application.migrations.seed_settings
        settings        = var.application.migrations.settings
        resources       = var.application.migrations.resources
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

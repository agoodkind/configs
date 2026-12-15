# This file defines Kubernetes secrets, CA data, and Helm releases for Tack apps.

resource "kubernetes_secret_v1" "application" {
  for_each = local.application_secrets

  metadata {
    name      = each.value.name
    namespace = var.namespace
  }

  data_wo          = local.application_secret_data[each.key]
  data_wo_revision = each.value.revision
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
    yamlencode(merge({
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
    }, local.opensearch_ca_values))
  ]

  depends_on = [
    kubernetes_secret_v1.application,
    kubernetes_config_map_v1.ledger_ca,
    helm_release.opensearch,
  ]
}

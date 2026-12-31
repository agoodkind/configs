# This file defines Kubernetes secrets and Helm releases that Tack workspaces deploy for application workloads.

resource "kubernetes_secret_v1" "application" {
  for_each = local.application_secrets

  metadata {
    name      = each.value.name
    namespace = var.namespace
  }

  data_wo          = local.application_secret_data[each.key]
  data_wo_revision = each.value.revision
}

locals {
  tack_helm_timeout = 900
  application_helm_values = {
    workloadsEnabled  = var.application.workloads_enabled
    migrationsEnabled = var.application.migrations_enabled
    images = {
      server   = var.application.server_image
      ops      = var.application.ops_image
      consumer = var.application.consumer_image
    }
    foundationdb = {
      configMap = var.application.foundationdb.config_map
      secret    = var.application.foundationdb.secret
      key       = var.application.foundationdb.key
    }
    hostAliases    = var.application.host_aliases
    environment    = var.application.environment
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
      identity     = var.application.migrations.identity
      secret       = var.application.migrations.secret_name
      seed         = var.application.migrations.seed
      seedSecret   = var.application.migrations.seed_secret_name
      seedSettings = var.application.migrations.seed_settings
      settings     = var.application.migrations.settings
      resources    = var.application.migrations.resources
    }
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
  timeout    = local.tack_helm_timeout

  values = [
    yamlencode(local.tack_helm_values)
  ]

  depends_on = [
    kubernetes_secret_v1.application,
    helm_release.tidb,
    helm_release.kafka,
    helm_release.foundationdb,
    helm_release.opensearch,
  ]
}

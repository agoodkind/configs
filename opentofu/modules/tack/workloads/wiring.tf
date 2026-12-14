# This file defines derived maps, pod annotations, and release outputs that Tack workloads resources and module outputs reference.

locals {
  tidb_releases = {
    for key, cfg in { (local.singleton_key) = var.tidb } : key => cfg if cfg != null
  }
  tidb_restore_releases = {
    for key, cfg in { (local.singleton_key) = var.tidb_restore } : key => cfg if cfg != null
  }
  kafka_releases = {
    for key, cfg in { (local.singleton_key) = var.kafka } : key => cfg if cfg != null
  }
  foundationdb_releases = {
    for key, cfg in { (local.singleton_key) = var.foundationdb } : key => cfg if cfg != null
  }
  seaweedfs_backup_releases = {
    for key, cfg in { (local.singleton_key) = var.seaweedfs_backup } : key => cfg if cfg != null
  }

  has_ledger_ca = var.application.ledger_ca.config_map_name != local.empty_string
  ledger_ca_config_maps = {
    for key, cfg in { (local.singleton_key) = var.application.ledger_ca } : key => cfg if local.has_ledger_ca
  }
  ledger_ca_annotations = local.has_ledger_ca ? {
    (local.ledger_ca_annotation_key) = sha256(var.application.ledger_ca.pem)
  } : {}

  app_secret_annotations = {
    (local.secret_versions_annotation_key) = var.application.app.secret_versions_json
  }
  consumer_secret_annotations = var.application.consumer.secret_versions_json != local.empty_string ? {
    (local.secret_versions_annotation_key) = var.application.consumer.secret_versions_json
  } : {}

  app_pod_annotations      = merge(local.app_secret_annotations, local.ledger_ca_annotations)
  consumer_pod_annotations = merge(local.consumer_secret_annotations, local.ledger_ca_annotations)

  has_dedicated_consumer_secret = var.application.consumer.enabled && var.application.consumer.secret_name != local.empty_string && var.application.consumer.secret_name != var.application.app.secret_name
  consumer_secrets = {
    for key, cfg in { (local.singleton_key) = var.application.consumer } : key => cfg if local.has_dedicated_consumer_secret
  }

  has_dedicated_migration_secret = var.application.migrations_enabled && var.application.migrations.secret_name != local.empty_string && var.application.migrations.secret_name != var.application.app.secret_name
  migration_secrets = {
    for key, cfg in { (local.singleton_key) = var.application.migrations } : key => cfg if local.has_dedicated_migration_secret
  }

  has_role_secret = var.application.migrations_enabled && var.application.migrations.initialize_roles && var.application.migrations.role_secret_name != local.empty_string
  role_secrets = {
    for key, cfg in { (local.singleton_key) = var.application.migrations } : key => cfg if local.has_role_secret
  }

  has_seed_secret = var.application.migrations_enabled && var.application.migrations.seed && var.application.migrations.seed_secret_name != local.empty_string
  seed_secrets = {
    for key, cfg in { (local.singleton_key) = var.application.migrations } : key => cfg if local.has_seed_secret
  }

  release_names = {
    tidb             = try(helm_release.tidb[local.singleton_key].name, null)
    tidb_restore     = try(helm_release.tidb_restore[local.singleton_key].name, null)
    kafka            = try(helm_release.kafka[local.singleton_key].name, null)
    foundationdb     = try(helm_release.foundationdb[local.singleton_key].name, null)
    seaweedfs_backup = try(helm_release.seaweedfs_backup[local.singleton_key].name, null)
    tack             = helm_release.tack.name
  }

  foundationdb_config_map_name = try("${helm_release.foundationdb[local.singleton_key].name}${local.fdb_config_map_suffix}", null)
}

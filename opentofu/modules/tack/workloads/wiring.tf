# This file defines derived maps and annotations that Tack workload resources read.

locals {
  app           = var.application.app
  consumer      = var.application.consumer
  migrations    = var.application.migrations
  ledger_ca     = var.application.ledger_ca
  opensearch_ca = var.application.opensearch_ca

  tidb_releases = {
    for release in [var.tidb] :
    release.release_name => release
    if release != null
  }

  tidb_restore_releases = {
    for release in [var.tidb_restore] :
    release.release_name => release
    if release != null
  }

  tidb_backup_secrets = merge(
    {
      for release in [var.tidb_restore] :
      release.backup_secret_name => {
        name     = release.backup_secret_name
        revision = release.backup_secret_revision
      }
      if release != null
    },
    {
      for release in [var.tidb] :
      release.backup_secret_name => {
        name     = release.backup_secret_name
        revision = release.backup_secret_revision
      }
      if release != null
    },
  )

  kafka_releases = {
    for release in [var.kafka] :
    release.release_name => release
    if release != null
  }

  foundationdb_releases = {
    for release in [var.foundationdb] :
    release.release_name => release
    if release != null
  }

  foundationdb_backup_secrets = {
    for key, release in local.foundationdb_releases :
    release.backup.secret_name => release.backup
    if release.backup.enabled
  }

  opensearch_releases = {
    for release in [var.opensearch] :
    release.release_name => release
    if release != null
  }

  opensearch_runtime_secrets = {
    for release in [var.opensearch] :
    release.runtime_secret_name => {
      name     = release.runtime_secret_name
      revision = release.runtime_secret_revision
    }
    if release != null
  }

  opensearch_maintenance_releases = {
    for release in [var.opensearch] :
    release.release_name => release
    if release != null && contains(compact([release.maintenance_secret_name]), release.maintenance_secret_name)
  }

  opensearch_maintenance_secrets = {
    for key, release in local.opensearch_maintenance_releases :
    release.maintenance_secret_name => {
      name     = release.maintenance_secret_name
      revision = release.maintenance_secret_revision
    }
  }

  opensearch_runtime_roles = {
    for key, release in local.opensearch_releases :
    key => {
      name         = release.runtime_role
      cluster_name = release.release_name
      cluster_permissions = tolist(concat(
        local.opensearch_runtime_base_cluster_permissions,
        [
          for enabled in [release.runtime_node_stats_enabled] :
          local.opensearch_node_stats_permission
          if enabled
        ],
      ))
      users = tolist(concat(
        [release.runtime_user],
        [
          for _ in compact([release.maintenance_secret_name]) :
          release.maintenance_user
        ],
      ))
    }
  }

  opensearch_ca_values = {
    for secret in compact([local.opensearch_ca.secret_name]) :
    local.opensearch_ca_values_key => {
      secret = secret
      key    = local.opensearch_ca.key
    }
  }

  tack_helm_values = merge(
    local.application_helm_values,
    local.opensearch_ca_values,
  )

  seaweedfs_backup_releases = {
    for release in [var.seaweedfs_backup] :
    release.release_name => release
    if release != null
  }

  ledger_ca_config_maps = {
    for name in compact([local.ledger_ca.config_map_name]) :
    name => local.ledger_ca
  }

  ledger_ca_annotations = {
    for _ in compact([local.ledger_ca.config_map_name]) :
    local.annotation_keys.ledger_ca => sha256(local.ledger_ca.pem)
  }

  app_secret_annotations = {
    for versions in compact([local.app.secret_versions_json]) :
    local.annotation_keys.secret_versions => versions
  }

  consumer_secret_annotations = {
    for versions in compact([local.consumer.secret_versions_json]) :
    local.annotation_keys.secret_versions => versions
  }

  app_pod_annotations = merge(
    local.app_secret_annotations,
    local.ledger_ca_annotations,
  )

  consumer_pod_annotations = merge(
    local.consumer_secret_annotations,
    local.ledger_ca_annotations,
  )

  secret_specs = {
    app = {
      enabled  = true
      name     = local.app.secret_name
      revision = local.app.secret_revision
    }
    consumer = {
      enabled = alltrue([
        local.consumer.enabled,
        local.consumer.secret_name != local.app.secret_name,
      ])
      name     = local.consumer.secret_name
      revision = local.consumer.secret_revision
    }
    migrations = {
      enabled = alltrue([
        var.application.migrations_enabled,
        local.migrations.secret_name != local.app.secret_name,
      ])
      name     = local.migrations.secret_name
      revision = local.migrations.secret_revision
    }
    roles = {
      enabled = alltrue([
        var.application.migrations_enabled,
        local.migrations.initialize_roles,
      ])
      name     = local.migrations.role_secret_name
      revision = local.migrations.role_secret_revision
    }
    seed = {
      enabled = alltrue([
        var.application.migrations_enabled,
        local.migrations.seed,
      ])
      name     = local.migrations.seed_secret_name
      revision = local.migrations.seed_secret_revision
    }
  }

  application_secrets = {
    for role, secret in local.secret_specs :
    role => secret
    if secret.enabled && contains(compact([secret.name]), secret.name)
  }

  application_secret_data = {
    app        = var.app_secret_data
    consumer   = var.consumer_secret_data
    migrations = var.migration_secret_data
    roles      = var.role_secret_data
    seed       = var.seed_secret_data
  }

  release_names = {
    tidb             = one(values(helm_release.tidb)[*].name)
    tidb_restore     = one(values(helm_release.tidb_restore)[*].name)
    kafka            = one(values(helm_release.kafka)[*].name)
    foundationdb     = one(values(helm_release.foundationdb)[*].name)
    opensearch       = one(values(helm_release.opensearch)[*].name)
    seaweedfs_backup = one(values(helm_release.seaweedfs_backup)[*].name)
    tack             = helm_release.tack.name
  }

  foundationdb_config_map_name = one([
    for release in values(helm_release.foundationdb) :
    "${release.name}${local.fdb_config_map_suffix}"
  ])
}

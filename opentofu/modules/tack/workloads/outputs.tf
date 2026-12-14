# This file defines module outputs that Tack deployment workspaces read for namespace, Helm release names, and FoundationDB cluster configuration.

output "namespace" {
  description = "Kubernetes namespace hosting Tack workloads."
  value       = var.namespace
}

output "release_names" {
  description = "Helm release names managed by this module."
  value = {
    tidb             = var.tidb != null ? helm_release.tidb[0].name : null
    tidb_restore     = var.tidb_restore != null ? helm_release.tidb_restore[0].name : null
    kafka            = var.kafka != null ? helm_release.kafka[0].name : null
    foundationdb     = var.foundationdb != null ? helm_release.foundationdb[0].name : null
    seaweedfs_backup = var.seaweedfs_backup != null ? helm_release.seaweedfs_backup[0].name : null
    tack             = helm_release.tack.name
  }
}

output "foundationdb_config_map_name" {
  description = "ConfigMap name for FoundationDB cluster configuration when FoundationDB is enabled."
  value       = var.foundationdb != null ? "${var.foundationdb.release_name}-config" : null
}

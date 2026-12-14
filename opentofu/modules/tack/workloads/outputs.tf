# This file defines module outputs that Tack deployment workspaces read for namespace, Helm release names, and FoundationDB cluster configuration.

output "namespace" {
  description = "Kubernetes namespace hosting Tack workloads."
  value       = var.namespace
}

output "release_names" {
  description = "Helm release names managed by this module."
  value       = local.release_names
}

output "foundationdb_config_map_name" {
  description = "ConfigMap name for FoundationDB cluster configuration when FoundationDB is enabled."
  value       = local.foundationdb_config_map_name
}

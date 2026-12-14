# This file defines outputs that Tack workspaces read for release and cluster names.

output "namespace" {
  description = "Kubernetes namespace hosting Tack workloads."
  value       = var.namespace
}

output "release_names" {
  description = "Helm release names managed by this module."
  value       = local.release_names
}

output "foundationdb_config_map_name" {
  description = "FoundationDB cluster ConfigMap name when FoundationDB is enabled."
  value       = local.foundationdb_config_map_name
}

# This file exports ordinary Terrakube workspace IDs and state paths that operators use for state migration and queue configuration.

output "workspace_ids" {
  value = local.workspace_ids
}

locals {
  state_key_format = "tfstate/%s/%s/terraform.tfstate"
}

output "workspace_state_keys" {
  description = "Object key for each ordinary workspace's current state in Terrakube storage."
  value       = local.workspace_state_keys
}

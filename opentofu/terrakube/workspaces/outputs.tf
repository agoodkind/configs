# This file exports Terrakube organization, template, and workspace IDs and state paths that operators use for state migration and queue configuration.

output "organization_id" {
  value = terrakube_organization.goodkind_io.id
}

output "template_ids" {
  value = {
    plan_only          = terrakube_organization_template.plan_only.id
    plan_and_apply     = terrakube_organization_template.plan_and_apply.id
    plan_approve_apply = terrakube_organization_template.plan_approve_apply.id
  }
}

output "workspace_ids" {
  value = local.workspace_ids
}

locals {
  state_key_format = "tfstate/%s/%s/terraform.tfstate"
}

output "workspace_state_keys" {
  description = "Object key for each workspace's current state in Terrakube storage."
  value       = local.workspace_state_keys
}

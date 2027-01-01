# This file derives sorted protected and restricted workspace name lists and exports maintenance contract outputs.

locals {
  protected_aliases = merge(local.protected_approle_aliases, local.protected_bootstrap_aliases)
  protected_roles = merge(local.protected_workspaces, {
    for alias, workspace in local.protected_aliases :
    alias => lookup(local.protected_workspaces, workspace, local.lookup_default)
  })
  protected_workspace_names  = sort(keys(local.protected_roles))
  restricted_workspace_names = sort(concat(local.protected_workspace_names, local.control_workspaces))
}

output "protected_workspaces" {
  value = local.protected_roles
}

output "protected_approle_aliases" {
  value = local.protected_approle_aliases
}

output "protected_guests" {
  value = local.protected_guests
}

output "control_workspaces" {
  value = local.control_workspaces
}

output "protected_workspace_names" {
  value = local.protected_workspace_names
}

output "restricted_workspace_names" {
  value = local.restricted_workspace_names
}

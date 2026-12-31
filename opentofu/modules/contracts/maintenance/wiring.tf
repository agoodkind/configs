# This file derives sorted protected and restricted workspace name lists and exports maintenance contract outputs.

locals {
  protected_workspace_names  = sort(keys(local.protected_workspaces))
  restricted_workspace_names = sort(concat(local.protected_workspace_names, local.control_workspaces))
}

output "protected_workspaces" {
  value = local.protected_workspaces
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

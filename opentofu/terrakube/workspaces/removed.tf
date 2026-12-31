# This file drops ordinary Terrakube workspaces and variables from terrakube/workspaces state without destroying live resources.

removed {
  from = terrakube_workspace_vcs.legacy_workspace

  lifecycle {
    destroy = false
  }
}

removed {
  from = terrakube_workspace_variable.legacy_vault_addr

  lifecycle {
    destroy = false
  }
}

removed {
  from = terrakube_workspace_variable.legacy_vault_role_id

  lifecycle {
    destroy = false
  }
}

removed {
  from = terrakube_workspace_variable.legacy_vault_secret_id

  lifecycle {
    destroy = false
  }
}

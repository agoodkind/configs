# This file drops secrets-protected policy state from secrets/workspaces without deleting an OpenBao policy owned by secrets/config.

removed {
  from = vault_policy.orphaned_secrets_protected

  lifecycle {
    destroy = false
  }
}

# This file drops ordinary workspace OpenBao policies, AppRoles, secret IDs, and KV credential entries from secrets/config state without destroying live resources.

removed {
  from = vault_policy.legacy_workspace

  lifecycle {
    destroy = false
  }
}

removed {
  from = vault_approle_auth_backend_role.legacy_workspace

  lifecycle {
    destroy = false
  }
}

removed {
  from = vault_approle_auth_backend_role_secret_id.legacy_workspace

  lifecycle {
    destroy = false
  }
}

removed {
  from = vault_kv_secret_v2.legacy_workspace_approle

  lifecycle {
    destroy = false
  }
}

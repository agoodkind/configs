# This file drops OpenBao OIDC auth backend and admin role state from secrets/config without destroying live authentication while secrets/sso adopts both resources.

removed {
  from = vault_jwt_auth_backend.oidc

  lifecycle {
    destroy = false
  }
}

removed {
  from = vault_jwt_auth_backend_role.admin

  lifecycle {
    destroy = false
  }
}

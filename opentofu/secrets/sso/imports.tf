# This file imports live OpenBao OIDC auth backend and admin role resources that secrets/sso adopts from secrets/config without replacement.

import {
  to = vault_jwt_auth_backend.oidc
  id = "oidc"
}

import {
  to = vault_jwt_auth_backend_role.admin
  id = "auth/oidc/role/admin"
}

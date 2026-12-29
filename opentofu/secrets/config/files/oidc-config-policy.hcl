# This file defines scoped OpenBao OIDC auth backend policy rules that secrets/config assigns to secrets-sso for managing human OIDC login.
path "sys/auth" {
  capabilities = ["read"]
}

path "sys/auth/oidc" {
  capabilities = ["create", "read", "update", "delete", "sudo"]
}

path "sys/auth/oidc/tune" {
  capabilities = ["read", "update"]
}

path "sys/mounts/auth/oidc" {
  capabilities = ["read"]
}

path "sys/mounts/auth/oidc/tune" {
  capabilities = ["read", "update"]
}

path "auth/oidc/*" {
  capabilities = ["create", "read", "update", "delete", "list"]
}

# This file defines OpenBao Cloudflare Access OIDC auth backend and administrator role resources that secrets/sso manages for human login.

locals {
  oidc_backend_path          = "oidc"
  oidc_backend_type          = "oidc"
  oidc_client_secret_path    = "secrets/cloudflare-oidc-client"
  oidc_client_secret_version = 2
  oidc_admin_role_name       = "admin"
  oidc_admin_policy_name     = "admin"
  oidc_admin_scopes          = ["email", "profile", "groups"]
  oidc_user_claim            = "email"
  oidc_groups_claim          = "groups"
  oidc_ui_callback_format    = "https://%s/ui/vault/auth/oidc/oidc/callback"
  oidc_cli_callback          = "http://localhost:8250/oidc/callback"
}

data "vault_kv_secret_v2" "cloudflare_oidc_client" {
  mount = local.kv_mount
  name  = local.oidc_client_secret_path
}

resource "vault_jwt_auth_backend" "oidc" {
  path                          = local.oidc_backend_path
  type                          = local.oidc_backend_type
  oidc_discovery_url            = local.oidc_discovery_url
  oidc_client_id                = local.oidc_client_id
  oidc_client_secret_wo         = local.oidc_client_secret
  oidc_client_secret_wo_version = local.oidc_client_secret_version
  default_role                  = local.oidc_admin_role_name
}

resource "vault_jwt_auth_backend_role" "admin" {
  backend               = vault_jwt_auth_backend.oidc.path
  role_name             = local.oidc_admin_role_name
  role_type             = local.oidc_backend_type
  user_claim            = local.oidc_user_claim
  groups_claim          = local.oidc_groups_claim
  oidc_scopes           = local.oidc_admin_scopes
  allowed_redirect_uris = local.oidc_redirect_uris
  token_policies        = [local.oidc_admin_policy_name]

  bound_claims = {
    groups = local.admin_group
  }
}

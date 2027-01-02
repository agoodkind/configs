# This file reads ephemeral Terrakube API credentials and per-workspace OpenBao AppRole secrets without saving secret values in state.

locals {
  github_app_path               = "terrakube_workspaces/github-app"
  terrakube_api_token_path      = "terrakube_workspaces/terrakube-api-token"
  terrakube_api_endpoint_format = "https://%s"
  approle_login_path            = "auth/approle/login"
  approle_secret_path_format    = "terrakube_workspaces/%s/%s"
  lookup_default                = null
}

ephemeral "vault_kv_secret_v2" "github_app" {
  mount = local.secrets_kv_mount
  name  = local.github_app_path
}

ephemeral "vault_kv_secret_v2" "terrakube_api_token" {
  mount = local.secrets_kv_mount
  name  = local.terrakube_api_token_path
}

ephemeral "vault_kv_secret_v2" "workspace_approle" {
  for_each = local.secrets_enabled_workspaces

  mount = local.secrets_kv_mount
  name  = lookup(local.workspace_approle_paths, each.key, local.lookup_default)
}

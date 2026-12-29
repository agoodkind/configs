# This file defines OpenBao KV v2 mount, OIDC login, AppRole auth, and discovered workspace RBAC policies that secrets/config manages declaratively.

locals {
  approle_login_path             = "auth/approle/login"
  kv_mount_type                  = "kv"
  kv_version                     = "2"
  approle_backend_type           = "approle"
  oidc_backend_path              = "oidc"
  oidc_backend_type              = "oidc"
  oidc_client_secret_path        = "secrets/cloudflare-oidc-client"
  oidc_client_secret_version     = 2
  oidc_admin_role_name           = "admin"
  oidc_admin_scopes              = ["email", "profile", "groups"]
  oidc_user_claim                = "email"
  oidc_groups_claim              = "groups"
  admin_policy_name              = "admin"
  admin_policy_file              = "files/admin-policy.hcl"
  oidc_config_policy_name        = "oidc-config"
  oidc_config_policy_file        = "files/oidc-config-policy.hcl"
  snapshot_policy_name           = "raft-snapshot"
  snapshot_policy_file           = "files/snapshot-policy.hcl"
  kubernetes_auth_type           = "kubernetes"
  kubernetes_in_cluster_host     = "https://kubernetes.default.svc"
  snapshot_role_name             = "snapshot"
  snapshot_service_accounts      = ["secrets-snapshot"]
  snapshot_namespaces            = ["secrets"]
  workspace_policy_template      = "files/workspace-policy.hcl.tftpl"
  oidc_ui_callback_format        = "https://%s/ui/vault/auth/oidc/oidc/callback"
  oidc_cli_callback              = "http://localhost:8250/oidc/callback"
  access_root_relative           = "../.."
  access_yaml_glob               = "*/**/secrets-access.yaml"
  writers_key                    = "writers"
  empty_map                      = {}
  empty_list                     = []
  path_join_format               = "%s/%s"
  approle_secret_path_format     = "terrakube_workspaces/%s"
  workspace_policy_prefix_format = "workspace-%s"
  default_secret_id_version      = 1
  secret_id_version_overrides    = {}
  workspace_extra_policy_names = {
    secrets-sso = ["oidc-config"]
  }
  lookup_default = null
}

resource "vault_mount" "secret" {
  path = local.kv_mount
  type = local.kv_mount_type
  options = {
    version = local.kv_version
  }
}

resource "vault_auth_backend" "approle" {
  type = local.approle_backend_type
}

resource "vault_policy" "admin" {
  name   = local.admin_policy_name
  policy = local.admin_policy_hcl
}

resource "vault_policy" "oidc_config" {
  name   = local.oidc_config_policy_name
  policy = local.oidc_config_policy_hcl
}

data "vault_kv_secret_v2" "cloudflare_oidc_client" {
  mount = vault_mount.secret.path
  name  = local.oidc_client_secret_path
}

resource "vault_policy" "snapshot" {
  name   = local.snapshot_policy_name
  policy = local.snapshot_policy_hcl
}

resource "vault_auth_backend" "kubernetes" {
  type = local.kubernetes_auth_type
}

resource "vault_kubernetes_auth_backend_config" "collingwood" {
  backend         = vault_auth_backend.kubernetes.path
  kubernetes_host = local.kubernetes_in_cluster_host
}

resource "vault_kubernetes_auth_backend_role" "snapshot" {
  backend                          = vault_auth_backend.kubernetes.path
  role_name                        = local.snapshot_role_name
  bound_service_account_names      = local.snapshot_service_accounts
  bound_service_account_namespaces = local.snapshot_namespaces
  token_policies                   = [vault_policy.snapshot.name]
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
  token_policies        = [vault_policy.admin.name]

  bound_claims = {
    groups = local.admin_group
  }
}

resource "vault_policy" "workspace" {
  for_each = local.workspace_access

  name   = each.value.policy_name
  policy = lookup(local.workspace_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role" "workspace" {
  for_each = local.workspace_access

  backend        = vault_auth_backend.approle.path
  role_name      = each.key
  token_policies = lookup(local.workspace_token_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role_secret_id" "workspace" {
  for_each = local.workspace_access

  backend   = vault_auth_backend.approle.path
  role_name = lookup(local.workspace_role_names, each.key, local.lookup_default)
}

resource "vault_kv_secret_v2" "workspace_approle" {
  for_each = local.workspace_access

  mount                = vault_mount.secret.path
  name                 = lookup(local.workspace_approle_paths, each.key, local.lookup_default)
  data_json_wo         = lookup(local.workspace_approle_payloads, each.key, local.lookup_default)
  data_json_wo_version = each.value.secret_id_version
}

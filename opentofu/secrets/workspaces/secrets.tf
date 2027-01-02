# This file defines OpenBao RBAC policies, AppRoles, secret IDs, and KV credential entries that secrets/workspaces manages for ordinary workspaces.

locals {
  approle_backend_path           = "approle"
  workspace_policy_template      = "files/workspace-policy.hcl.tftpl"
  access_root_relative           = "../.."
  access_yaml_glob               = "*/**/secrets-access.yaml"
  tier_key                       = "tier"
  tier_default                   = "ordinary"
  managed_tier                   = "ordinary"
  writers_key                    = "writers"
  empty_map                      = {}
  empty_list                     = []
  path_join_format               = "%s/%s"
  approle_secret_path_format     = "terrakube_workspaces/%s"
  ordinary_approle_secret_format = "terrakube_workspaces/ordinary/%s"
  workspace_policy_prefix_format = "workspace-%s"
  ordinary_policy_prefix_format  = "ordinary-%s"
  ordinary_role_prefix_format    = "ordinary-%s"
  default_secret_id_version      = 2
  ordinary_secret_id_version     = 1
  secret_id_version_overrides    = {}
  workspace_extra_policy_names = {
    secrets-sso = ["oidc-config"]
  }
  lookup_default = null
}

resource "vault_policy" "workspace" {
  for_each = local.workspace_access

  name   = each.value.policy_name
  policy = lookup(local.workspace_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role" "workspace" {
  for_each = local.workspace_access

  backend        = local.approle_backend_path
  role_name      = each.key
  token_policies = lookup(local.workspace_token_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role_secret_id" "workspace" {
  for_each = local.workspace_access

  backend   = local.approle_backend_path
  role_name = lookup(local.workspace_role_names, each.key, local.lookup_default)
}

resource "vault_kv_secret_v2" "workspace_approle" {
  for_each = local.workspace_access

  mount                = local.kv_mount
  name                 = lookup(local.workspace_approle_paths, each.key, local.lookup_default)
  data_json_wo         = lookup(local.workspace_approle_payloads, each.key, local.lookup_default)
  data_json_wo_version = each.value.secret_id_version
}

resource "vault_policy" "ordinary" {
  for_each = local.workspace_access

  name   = each.value.ordinary_policy_name
  policy = lookup(local.workspace_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role" "ordinary" {
  for_each = local.workspace_access

  backend        = local.approle_backend_path
  role_name      = each.value.ordinary_role_name
  token_policies = lookup(local.ordinary_workspace_token_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role_secret_id" "ordinary" {
  for_each = local.workspace_access

  backend   = local.approle_backend_path
  role_name = lookup(local.ordinary_workspace_role_names, each.key, local.lookup_default)
}

resource "vault_kv_secret_v2" "ordinary_approle" {
  for_each = local.workspace_access

  mount                = local.kv_mount
  name                 = lookup(local.ordinary_workspace_approle_paths, each.key, local.lookup_default)
  data_json_wo         = lookup(local.ordinary_workspace_approle_payloads, each.key, local.lookup_default)
  data_json_wo_version = each.value.ordinary_secret_id_version
}

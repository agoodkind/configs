# This file defines OpenBao RBAC policies, AppRoles, secret IDs, and KV credential entries that secrets/protected manages for protected workspaces.

locals {
  approle_backend_path           = "approle"
  workspace_policy_template      = "files/workspace-policy.hcl.tftpl"
  access_root_relative           = "../.."
  access_yaml_glob               = "*/**/secrets-access.yaml"
  tier_key                       = "tier"
  tier_default                   = "ordinary"
  managed_tier                   = "protected"
  writers_key                    = "writers"
  empty_map                      = {}
  empty_list                     = []
  path_join_format               = "%s/%s"
  approle_secret_path_format     = "terrakube_workspaces/protected/%s"
  workspace_policy_prefix_format = "protected-%s"
  workspace_role_prefix_format   = "protected-%s"
  default_secret_id_version      = 1
  secret_id_version_overrides    = {}
  workspace_aliases = {
    proxmox-access-vp6670 = "collingwood-vp6670-1-access"
    vp6670                = "collingwood-vp6670-1-host"
  }
  lookup_default = null
}

resource "vault_policy" "protected" {
  for_each = local.workspace_access

  name   = each.value.policy_name
  policy = lookup(local.workspace_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role" "protected" {
  for_each = local.workspace_access

  backend        = local.approle_backend_path
  role_name      = each.value.role_name
  token_policies = lookup(local.workspace_token_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role_secret_id" "protected" {
  for_each = local.workspace_access

  backend   = local.approle_backend_path
  role_name = lookup(local.workspace_role_names, each.key, local.lookup_default)
}

resource "vault_kv_secret_v2" "protected_approle" {
  for_each = local.workspace_access

  mount                = local.kv_mount
  name                 = lookup(local.workspace_approle_paths, each.key, local.lookup_default)
  data_json_wo         = lookup(local.workspace_approle_payloads, each.key, local.lookup_default)
  data_json_wo_version = each.value.secret_id_version
}

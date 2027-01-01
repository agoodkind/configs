# This file defines OpenBao RBAC policies, AppRoles, secret IDs, and KV credential entries that secrets/workspaces manages for ordinary workspaces.

locals {
  # Keep current AppRoles available while OpenBao prepares credentials for new workspace names.
  workspace_aliases = {
    collingwood-r640-1-host     = "r640"
    collingwood-r640-1-access   = "proxmox-access-r640"
    collingwood-vp6670-1-guests = "vp6670-guests"
    collingwood-xr11-1-host     = "xr11"
    collingwood-xr11-1-access   = "proxmox-access-xr11"
    suburban-p8z68-1-host       = "p8z68"
    suburban-p8z68-1-access     = "proxmox-access-p8z68"
  }

  approle_backend_path           = "approle"
  workspace_policy_template      = "files/workspace-policy.hcl.tftpl"
  access_root_relative           = "../.."
  access_yaml_glob               = "*/**/secrets-access.yaml"
  writers_key                    = "writers"
  empty_map                      = {}
  empty_list                     = []
  path_join_format               = "%s/%s"
  approle_secret_path_format     = "terrakube_workspaces/%s"
  workspace_policy_prefix_format = "workspace-%s"
  default_secret_id_version      = 2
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

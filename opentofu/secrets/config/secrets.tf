# This file defines OpenBao KV v2 mount, AppRole auth, Kubernetes auth, and discovered workspace RBAC policies that secrets/config manages declaratively.

locals {
  approle_login_path                = "auth/approle/login"
  kv_mount_type                     = "kv"
  kv_version                        = "2"
  approle_backend_type              = "approle"
  admin_policy_name                 = "admin"
  admin_policy_file                 = "files/admin-policy.hcl"
  oidc_config_policy_name           = "oidc-config"
  oidc_config_policy_file           = "files/oidc-config-policy.hcl"
  snapshot_policy_name              = "raft-snapshot"
  snapshot_policy_file              = "files/snapshot-policy.hcl"
  workspace_manager_policy_name     = "workspace-manager"
  workspace_manager_policy_file     = "files/workspace-manager-policy.hcl.tftpl"
  protected_manager_policy_name     = "protected-manager"
  protected_manager_policy_file     = "files/protected-manager-policy.hcl.tftpl"
  terrakube_deployments_policy_name = "terrakube-deployments"
  terrakube_deployments_policy_file = "files/terrakube-deployments-policy.hcl.tftpl"
  approle_secret_prefix             = "terrakube_workspaces"
  kubernetes_auth_type              = "kubernetes"
  kubernetes_in_cluster_host        = "https://kubernetes.default.svc"
  snapshot_role_name                = "snapshot"
  snapshot_service_accounts         = ["secrets-snapshot"]
  snapshot_namespaces               = ["secrets"]
  workspace_policy_template         = "files/workspace-policy.hcl.tftpl"
  access_root_relative              = "../.."
  access_yaml_glob                  = "*/**/secrets-access.yaml"
  tier_key                          = "tier"
  tier_default                      = "ordinary"
  control_tier                      = "control"
  legacy_managed_tiers              = ["control", "protected"]
  writers_key                       = "writers"
  empty_map                         = {}
  empty_list                        = []
  path_join_format                  = "%s/%s"
  approle_secret_path_format        = "terrakube_workspaces/%s"
  control_approle_secret_format     = "terrakube_workspaces/control/%s"
  workspace_policy_prefix_format    = "workspace-%s"
  control_policy_prefix_format      = "control-%s"
  control_role_prefix_format        = "control-%s"
  default_secret_id_version         = 1
  secret_id_version_overrides       = {}
  workspace_extra_policy_names = {
    secrets-protected     = ["protected-manager"]
    secrets-workspaces    = ["workspace-manager"]
    terrakube-deployments = ["terrakube-deployments"]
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

resource "vault_policy" "snapshot" {
  name   = local.snapshot_policy_name
  policy = local.snapshot_policy_hcl
}

resource "vault_policy" "workspace_manager" {
  name   = local.workspace_manager_policy_name
  policy = local.workspace_manager_policy_hcl
}

resource "vault_policy" "protected_manager" {
  name   = local.protected_manager_policy_name
  policy = local.protected_manager_policy_hcl
}

resource "vault_policy" "terrakube_deployments" {
  name   = local.terrakube_deployments_policy_name
  policy = local.terrakube_deployments_policy_hcl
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

resource "vault_policy" "control" {
  for_each = local.control_workspace_access

  name   = each.value.policy_name
  policy = lookup(local.control_workspace_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role" "control" {
  for_each = local.control_workspace_access

  backend        = vault_auth_backend.approle.path
  role_name      = each.value.role_name
  token_policies = lookup(local.control_workspace_token_policies, each.key, local.lookup_default)
}

resource "vault_approle_auth_backend_role_secret_id" "control" {
  for_each = local.control_workspace_access

  backend   = vault_auth_backend.approle.path
  role_name = lookup(local.control_workspace_role_names, each.key, local.lookup_default)
}

resource "vault_kv_secret_v2" "control_approle" {
  for_each = local.control_workspace_access

  mount                = vault_mount.secret.path
  name                 = lookup(local.control_workspace_approle_paths, each.key, local.lookup_default)
  data_json_wo         = lookup(local.control_workspace_approle_payloads, each.key, local.lookup_default)
  data_json_wo_version = each.value.secret_id_version
}

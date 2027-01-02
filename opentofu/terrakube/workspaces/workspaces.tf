# This file declares Terrakube VCS workspaces, version defaults, and scoped OpenBao environment variables that terrakube/workspaces manages.

locals {
  repository_url         = "https://github.com/agoodkind/configs.git"
  repository_branch      = "main"
  tofu_version           = "1.13.14"
  secrets_access_key     = "secrets_access"
  secrets_access_default = false
  policy_bundle_key      = "policy_bundle"
  policy_bundle_default  = ""
  env_variable_category  = "ENV"

  workspaces = {
    collingwood-vp6670-1-access = {
      folder         = "/opentofu/collingwood/vp6670-1/access"
      token_version  = 3
      secrets_access = true
      secrets_tier   = "protected"
      policy_bundle  = "critical_graph"
      description    = "Proxmox automation user, resource pools, and scoped API tokens on vp6670"
    }
    collingwood-vp6670-1-bootstrap = {
      folder        = "/opentofu/collingwood/vp6670-1/bootstrap"
      policy_bundle = "critical_graph"
      description   = "Collingwood infrastructure K3s virtual machines on vp6670"
    }
    collingwood-vp6670-1-host = {
      folder         = "/opentofu/collingwood/vp6670-1/host"
      token_version  = 3
      secrets_access = true
      secrets_tier   = "protected"
      policy_bundle  = "critical_graph"
      description    = "Proxmox host, SR-IOV networking, base setup, and guests on vp6670"
    }
    kubernetes-infra-collingwood = {
      folder        = "/opentofu/kubernetes/infra/collingwood"
      policy_bundle = "critical_graph"
      description   = "Collingwood control-plane K3s cluster and tenant namespace RBAC credentials"
    }
    secrets-config = {
      folder        = "/opentofu/secrets/config"
      policy_bundle = "additive_credentials"
      description   = "OpenBao KV v2 mount, Dex OIDC login, AppRole auth, and per-workspace RBAC policies"
    }
    secrets-protected = {
      folder         = "/opentofu/secrets/protected"
      token_version  = 2
      secrets_access = true
      secrets_tier   = "control"
      policy_bundle  = "additive_credentials"
      description    = "OpenBao RBAC policies and AppRole credentials for protected infrastructure workspaces"
    }
    secrets-service = {
      folder        = "/opentofu/secrets/service"
      policy_bundle = "critical_graph"
      description   = "OpenBao secrets server, Raft storage, static auto-unseal, and Cloudflare Tunnel on Collingwood control-plane K3s"
    }
    secrets-workspaces = {
      folder         = "/opentofu/secrets/workspaces"
      token_version  = 2
      secrets_access = true
      secrets_tier   = "control"
      description    = "OpenBao per-workspace RBAC policies and AppRole credentials for ordinary workspaces"
    }
    terrakube-deployments = {
      folder         = "/opentofu/terrakube/deployments"
      token_version  = 2
      secrets_access = true
      secrets_tier   = "control"
      description    = "Terrakube VCS workspaces, OpenBao AppRole variables, and schedules for ordinary workspaces"
    }
    terrakube-service = {
      folder         = "/opentofu/terrakube/service"
      token_version  = 2
      secrets_access = true
      secrets_tier   = "protected"
      policy_bundle  = "critical_graph"
      description    = "Terrakube service, PostgreSQL, Dex, OpenLDAP, nginx proxy, and Cloudflare Tunnel on Collingwood control-plane K3s"
    }
    terrakube-workspaces = {
      folder        = "/opentofu/terrakube/workspaces"
      policy_bundle = "additive_credentials"
      description   = "Terrakube organization, templates, workspaces, and OpenBao AppRole environment variables"
    }
  }
}

resource "terrakube_workspace_vcs" "workspace" {
  for_each = local.workspaces

  organization_id                     = terrakube_organization.goodkind_io.id
  name                                = each.key
  description                         = each.value.description
  execution_mode                      = "remote"
  repository                          = local.repository_url
  vcs_id                              = terrakube_vcs.github.id
  branch                              = local.repository_branch
  folder                              = each.value.folder
  template_id                         = terrakube_organization_template.plan_and_apply.id
  iac_type                            = "tofu"
  iac_version                         = local.tofu_version
  allow_remote_apply                  = false
  restrict_apply_to_configured_branch = false
  require_approve_to_apply            = true

  depends_on = [terrakube_team.admin]
}

resource "terrakube_workspace_variable" "vault_addr" {
  for_each = local.secrets_enabled_workspaces

  organization_id = terrakube_organization.goodkind_io.id
  workspace_id    = lookup(local.workspace_ids, each.key, local.lookup_default)
  key             = "VAULT_ADDR"
  value           = local.secrets_internal_url
  description     = "Internal OpenBao endpoint for ${each.key}"
  category        = local.env_variable_category
  sensitive       = false
  hcl             = false
}

resource "terrakube_workspace_variable" "vault_role_id" {
  for_each = local.secrets_enabled_workspaces

  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = lookup(local.workspace_ids, each.key, local.lookup_default)
  key              = "TF_VAR_vault_role_id"
  value_wo         = lookup(local.workspace_approle_role_ids, each.key, local.lookup_default)
  value_wo_version = each.value.token_version
  description      = "Scoped OpenBao AppRole role_id for ${each.key}"
  category         = local.env_variable_category
  sensitive        = true
  hcl              = false
}

resource "terrakube_workspace_variable" "vault_secret_id" {
  for_each = local.secrets_enabled_workspaces

  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = lookup(local.workspace_ids, each.key, local.lookup_default)
  key              = "TF_VAR_vault_secret_id"
  value_wo         = lookup(local.workspace_approle_secret_ids, each.key, local.lookup_default)
  value_wo_version = each.value.token_version
  description      = "Scoped OpenBao AppRole secret_id for ${each.key}"
  category         = local.env_variable_category
  sensitive        = true
  hcl              = false
}

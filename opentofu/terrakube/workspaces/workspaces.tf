# This file declares Terrakube VCS workspaces, version defaults, and scoped 1Password environment variables that terrakube/workspaces manages.

locals {
  repository_url            = "https://github.com/agoodkind/configs.git"
  repository_branch         = "main"
  tofu_version              = "1.13.13"
  service_account_auth_mode = "service_account"
  connect_auth_mode         = "connect"
  bootstrap_auth_mode       = "bootstrap"
  secrets_access_key        = "secrets_access"
  secrets_access_default    = false
  connect_host_url_format   = "https://%s"
  env_variable_category     = "ENV"

  workspaces = {
    kubernetes-infra-collingwood = {
      folder        = "/opentofu/kubernetes/infra/collingwood"
      auth_mode     = "service_account"
      op_token_item = "op-token-kubernetes-infra-collingwood"
      token_version = 1
      description   = "Collingwood control-plane K3s cluster and tenant namespace RBAC credentials"
    }
    kubernetes-tack-prod-collingwood = {
      folder         = "/opentofu/kubernetes/tack-prod/collingwood"
      auth_mode      = "connect"
      op_token_item  = "op-token-kubernetes-tack-prod-collingwood"
      token_version  = 2
      secrets_access = true
      description    = "Collingwood production Tack K3s cluster and namespace deployer credentials"
    }
    kubernetes-tack-qa-suburban = {
      folder         = "/opentofu/kubernetes/tack-qa/suburban"
      auth_mode      = "connect"
      op_token_item  = "op-token-kubernetes-tack-qa-suburban"
      token_version  = 1
      secrets_access = true
      description    = "Suburban QA Tack K3s cluster and namespace deployer credentials"
    }
    onepassword-connect = {
      folder        = "/opentofu/onepassword/connect"
      auth_mode     = "service_account"
      op_token_item = "op-token-onepassword-connect"
      token_version = 1
      description   = "1Password Connect service and Cloudflare Tunnel on Collingwood control-plane K3s"
    }
    secrets-config = {
      folder        = "/opentofu/secrets/config"
      auth_mode     = "bootstrap"
      op_token_item = ""
      token_version = 1
      description   = "OpenBao KV v2 mount, Dex OIDC login, AppRole auth, and per-workspace RBAC policies"
    }
    secrets-service = {
      folder        = "/opentofu/secrets/service"
      auth_mode     = "bootstrap"
      op_token_item = ""
      token_version = 1
      description   = "OpenBao secrets server, Raft storage, static auto-unseal, and Cloudflare Tunnel on Collingwood control-plane K3s"
    }
    p8z68 = {
      folder         = "/opentofu/p8z68"
      auth_mode      = "connect"
      op_token_item  = "op-token-suburban-host"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox host, networking, ACME, and guests on p8z68"
    }
    proxmox-access-p8z68 = {
      folder         = "/opentofu/proxmox/access/p8z68"
      auth_mode      = "connect"
      op_token_item  = "op-token-proxmox-access-p8z68"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox automation user, resource pools, and scoped API tokens on p8z68"
    }
    proxmox-access-r640 = {
      folder         = "/opentofu/proxmox/access/r640"
      auth_mode      = "connect"
      op_token_item  = "op-token-proxmox-access-r640"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox automation user, resource pools, and scoped API tokens on r640"
    }
    proxmox-access-vp6670 = {
      folder         = "/opentofu/proxmox/access/vp6670"
      auth_mode      = "connect"
      op_token_item  = "op-token-proxmox-access-vp6670"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox automation user, resource pools, and scoped API tokens on vp6670"
    }
    proxmox-access-xr11 = {
      folder         = "/opentofu/proxmox/access/xr11"
      auth_mode      = "connect"
      op_token_item  = "op-token-proxmox-access-xr11"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox automation user and scoped API tokens on xr11"
    }
    r640 = {
      folder         = "/opentofu/r640"
      auth_mode      = "connect"
      op_token_item  = "op-token-r640"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox host, networking, and base setup on r640"
    }
    seaweedfs-prod = {
      folder         = "/opentofu/seaweedfs/prod"
      auth_mode      = "connect"
      op_token_item  = "op-token-seaweedfs-prod"
      token_version  = 1
      secrets_access = true
      description    = "SeaweedFS S3 storage service on vp6670"
    }
    seaweedfs-qa = {
      folder         = "/opentofu/seaweedfs/qa"
      auth_mode      = "connect"
      op_token_item  = "op-token-seaweedfs-qa"
      token_version  = 1
      secrets_access = true
      description    = "SeaweedFS S3 storage service on p8z68"
    }
    seaweedfs-r640 = {
      folder         = "/opentofu/seaweedfs/r640"
      auth_mode      = "connect"
      op_token_item  = "op-token-seaweedfs-r640"
      token_version  = 1
      secrets_access = true
      description    = "SeaweedFS S3 cold storage service on r640"
    }
    shared-cloudflare-dns = {
      folder         = "/opentofu/shared/cloudflare-dns"
      auth_mode      = "connect"
      op_token_item  = "op-token-shared-cloudflare-dns"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare DNS zones, records, and certificate packs"
    }
    shared-cloudflare-tokens = {
      folder         = "/opentofu/shared/cloudflare-tokens"
      auth_mode      = "connect"
      op_token_item  = "op-token-shared-cloudflare-tokens"
      token_version  = 1
      secrets_access = true
      description    = "Scoped Cloudflare service API tokens minted into service vaults"
    }
    shared-cloudflare-waf = {
      folder         = "/opentofu/shared/cloudflare-waf"
      auth_mode      = "connect"
      op_token_item  = "op-token-shared-cloudflare-waf"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare WAF rulesets for goodkind.io"
    }
    shared-cloudflare-zero-trust = {
      folder         = "/opentofu/shared/cloudflare-zero-trust"
      auth_mode      = "connect"
      op_token_item  = "op-token-shared-cloudflare-zero-trust"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare Tunnels, routes, and Zero Trust Access applications"
    }
    shared-send-email-apt = {
      folder         = "/opentofu/shared/send-email-apt"
      auth_mode      = "connect"
      op_token_item  = "op-token-shared-send-email-apt"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare Pages project and DNS records for send-email APT repository"
    }
    tack-prod = {
      folder         = "/opentofu/tack/prod"
      auth_mode      = "connect"
      op_token_item  = "op-token-tack-prod"
      token_version  = 1
      secrets_access = true
      description    = "Tack production K3s cluster and workloads on vp6670"
    }
    tack-qa = {
      folder         = "/opentofu/tack/qa"
      auth_mode      = "connect"
      op_token_item  = "op-token-tack-qa"
      token_version  = 1
      secrets_access = true
      description    = "Tack QA K3s workloads on p8z68"
    }
    terrakube-service = {
      folder         = "/opentofu/terrakube/service"
      auth_mode      = "connect"
      op_token_item  = "op-token-terrakube-service"
      token_version  = 1
      secrets_access = true
      description    = "Terrakube service, PostgreSQL, Dex, OpenLDAP, nginx proxy, and Cloudflare Tunnel on Collingwood control-plane K3s"
    }
    terrakube-workspaces = {
      folder        = "/opentofu/terrakube/workspaces"
      auth_mode     = "connect"
      op_token_item = "op-token-terrakube-workspaces"
      token_version = 1
      description   = "Terrakube organization, templates, workspaces, and 1Password environment variables"
    }
    vp6670 = {
      folder         = "/opentofu/vp6670"
      auth_mode      = "connect"
      op_token_item  = "op-token-vp6670"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox host, SR-IOV networking, base setup, and guests on vp6670"
    }
    vp6670-infra = {
      folder        = "/opentofu/vp6670-infra"
      auth_mode     = "connect"
      op_token_item = "op-token-vp6670"
      token_version = 1
      description   = "Collingwood infrastructure K3s virtual machines on vp6670"
    }
    xr11 = {
      folder         = "/opentofu/xr11"
      auth_mode      = "connect"
      op_token_item  = "op-token-xr11"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox host, networking, ACME, and base setup on xr11"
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

resource "terrakube_workspace_variable" "op_service_account_token" {
  for_each = local.service_account_workspaces

  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = lookup(local.workspace_ids, each.key, null)
  key              = "OP_SERVICE_ACCOUNT_TOKEN"
  value_wo         = lookup(local.workspace_token_values, each.key, null)
  value_wo_version = each.value.token_version
  description      = "Read-only 1Password Business service account token for ${each.key}"
  category         = local.env_variable_category
  sensitive        = true
  hcl              = false
}

resource "terrakube_workspace_variable" "op_connect_host" {
  for_each = local.connect_workspaces

  organization_id = terrakube_organization.goodkind_io.id
  workspace_id    = lookup(local.workspace_ids, each.key, null)
  key             = "OP_CONNECT_HOST"
  value           = local.connect_host_url
  description     = "1Password Connect endpoint for ${each.key}"
  category        = local.env_variable_category
  sensitive       = false
  hcl             = false
}

resource "terrakube_workspace_variable" "op_connect_token" {
  for_each = local.connect_workspaces

  organization_id  = terrakube_organization.goodkind_io.id
  workspace_id     = lookup(local.workspace_ids, each.key, null)
  key              = "OP_CONNECT_TOKEN"
  value_wo         = lookup(local.workspace_token_values, each.key, null)
  value_wo_version = each.value.token_version
  description      = "Scoped 1Password Connect token for ${each.key}"
  category         = local.env_variable_category
  sensitive        = true
  hcl              = false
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

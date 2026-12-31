# This file declares Terrakube VCS workspaces, version defaults, and scoped OpenBao environment variables that terrakube/workspaces manages.

locals {
  repository_url         = "https://github.com/agoodkind/configs.git"
  repository_branch      = "main"
  tofu_version           = "1.13.14"
  secrets_access_key     = "secrets_access"
  secrets_access_default = false
  env_variable_category  = "ENV"

  workspaces = {
    idrac-proxy-service = {
      folder         = "/opentofu/idrac-proxy/service"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare Access JWT reverse proxy for Collingwood Dell iDRAC consoles"
    }
    kubernetes-infra-collingwood = {
      folder      = "/opentofu/kubernetes/infra/collingwood"
      description = "Collingwood control-plane K3s cluster and tenant namespace RBAC credentials"
    }
    kubernetes-monitoring-collingwood = {
      folder         = "/opentofu/kubernetes/monitoring/collingwood"
      token_version  = 1
      secrets_access = true
      description    = "Collingwood dedicated IPv6-only observability K3s cluster for ClickStack, Grafana, and Prometheus"
    }
    kubernetes-storage-collingwood = {
      folder         = "/opentofu/kubernetes/storage/collingwood"
      token_version  = 1
      secrets_access = true
      description    = "Collingwood dedicated storage K3s cluster for SeaweedFS"
    }
    kubernetes-storage-suburban = {
      folder         = "/opentofu/kubernetes/storage/suburban"
      token_version  = 1
      secrets_access = true
      description    = "Suburban dedicated storage K3s cluster for SeaweedFS"
    }
    kubernetes-tack-prod-collingwood = {
      folder         = "/opentofu/kubernetes/tack-prod/collingwood"
      token_version  = 2
      secrets_access = true
      description    = "Collingwood production Tack K3s cluster and namespace deployer credentials"
    }
    kubernetes-tack-qa-suburban = {
      folder         = "/opentofu/kubernetes/tack-qa/suburban"
      token_version  = 1
      secrets_access = true
      description    = "Suburban QA Tack K3s cluster and namespace deployer credentials"
    }
    monitoring-service = {
      folder         = "/opentofu/monitoring/service"
      token_version  = 1
      secrets_access = true
      description    = "Homelab observability workloads (ClickStack, Grafana, Prometheus, Alertmanager) on Collingwood monitoring K3s"
    }
    secrets-config = {
      folder      = "/opentofu/secrets/config"
      description = "OpenBao KV v2 mount, Dex OIDC login, AppRole auth, and per-workspace RBAC policies"
    }
    secrets-service = {
      folder      = "/opentofu/secrets/service"
      description = "OpenBao secrets server, Raft storage, static auto-unseal, and Cloudflare Tunnel on Collingwood control-plane K3s"
    }
    secrets-sso = {
      folder         = "/opentofu/secrets/sso"
      token_version  = 1
      secrets_access = true
      description    = "OpenBao Cloudflare Access OIDC login configuration"
    }
    secrets-workspaces = {
      folder         = "/opentofu/secrets/workspaces"
      token_version  = 1
      secrets_access = true
      description    = "OpenBao per-workspace RBAC policies and AppRole credentials for ordinary workspaces"
    }
    p8z68 = {
      folder         = "/opentofu/p8z68"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox host, networking, ACME, and guests on p8z68"
    }
    proxmox-access-p8z68 = {
      folder         = "/opentofu/proxmox/access/p8z68"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox automation user, resource pools, and scoped API tokens on p8z68"
    }
    proxmox-access-r640 = {
      folder         = "/opentofu/proxmox/access/r640"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox automation user, resource pools, and scoped API tokens on r640"
    }
    proxmox-access-vp6670 = {
      folder         = "/opentofu/proxmox/access/vp6670"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox automation user, resource pools, and scoped API tokens on vp6670"
    }
    proxmox-access-xr11 = {
      folder         = "/opentofu/proxmox/access/xr11"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox automation user and scoped API tokens on xr11"
    }
    r640 = {
      folder         = "/opentofu/r640"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox host, networking, and base setup on r640"
    }
    seaweedfs-collingwood = {
      folder         = "/opentofu/seaweedfs/collingwood"
      token_version  = 1
      secrets_access = true
      description    = "SeaweedFS S3 storage services in Collingwood (vp6670 and r640)"
    }
    seaweedfs-suburban = {
      folder         = "/opentofu/seaweedfs/suburban"
      token_version  = 1
      secrets_access = true
      description    = "SeaweedFS S3 storage service in Suburban (p8z68)"
    }
    shared-apt = {
      folder         = "/opentofu/shared/apt"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare Pages project and DNS records for apt.goodkind.io"
    }
    shared-cloudflare-dns = {
      folder         = "/opentofu/shared/cloudflare-dns"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare DNS zones, records, and certificate packs"
    }
    shared-cloudflare-r2 = {
      folder         = "/opentofu/shared/cloudflare-r2"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare R2 buckets and lifecycle policies"
    }
    shared-cloudflare-tokens = {
      folder         = "/opentofu/shared/cloudflare-tokens"
      token_version  = 1
      secrets_access = true
      description    = "Scoped Cloudflare service API tokens minted into service vaults"
    }
    shared-cloudflare-waf = {
      folder         = "/opentofu/shared/cloudflare-waf"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare WAF rulesets for goodkind.io"
    }
    shared-cloudflare-waf-silver-flare = {
      folder         = "/opentofu/shared/cloudflare-waf-silver-flare"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare firewall rules for the macOS runner broker on silver-flare.com"
    }
    shared-cloudflare-zero-trust = {
      folder         = "/opentofu/shared/cloudflare-zero-trust"
      token_version  = 1
      secrets_access = true
      description    = "Cloudflare Tunnels, routes, and Zero Trust Access applications"
    }
    shared-google-workspace = {
      folder         = "/opentofu/shared/google-workspace"
      token_version  = 1
      secrets_access = true
      description    = "Google Workspace Cloud Identity groups and memberships for infrastructure SSO"
    }
    shared-tailscale = {
      folder         = "/opentofu/shared/tailscale"
      token_version  = 1
      secrets_access = true
      description    = "Tailscale access rules and router enrollment for Terrakube"
    }
    tack-prod = {
      folder         = "/opentofu/tack/prod"
      token_version  = 1
      secrets_access = true
      description    = "Tack production K3s cluster and workloads on vp6670"
    }
    tack-qa = {
      folder         = "/opentofu/tack/qa"
      token_version  = 1
      secrets_access = true
      description    = "Tack QA K3s workloads on p8z68"
    }
    terrakube-deployments = {
      folder         = "/opentofu/terrakube/deployments"
      token_version  = 1
      secrets_access = true
      description    = "Terrakube VCS workspaces, OpenBao AppRole variables, and schedules for ordinary workspaces"
    }
    terrakube-service = {
      folder         = "/opentofu/terrakube/service"
      token_version  = 1
      secrets_access = true
      description    = "Terrakube service, PostgreSQL, Dex, OpenLDAP, nginx proxy, and Cloudflare Tunnel on Collingwood control-plane K3s"
    }
    terrakube-workspaces = {
      folder      = "/opentofu/terrakube/workspaces"
      description = "Terrakube organization, templates, workspaces, and OpenBao AppRole environment variables"
    }
    vp6670 = {
      folder         = "/opentofu/vp6670"
      token_version  = 1
      secrets_access = true
      description    = "Proxmox host, SR-IOV networking, base setup, and guests on vp6670"
    }
    vp6670-infra = {
      folder      = "/opentofu/vp6670-infra"
      description = "Collingwood infrastructure K3s virtual machines on vp6670"
    }
    xr11 = {
      folder         = "/opentofu/xr11"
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

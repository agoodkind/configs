# This file wires global contracts, vp6670 host metadata, secrets contracts, and proxmox/access module for proxmox/access/vp6670.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "host_inventory" {
  source = "../../../hosts/collingwood/vp6670/host"
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  secrets_kv_mount = module.secrets_contracts.kv_mount
  vault_role_id    = trimspace(var.vault_role_id)
  vault_secret_id  = trimspace(var.vault_secret_id)
  access_api_token = format(
    local.token_format,
    module.contracts.proxmox_access_token_principal,
    trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_access_api_token.data.value)),
  )
}

module "access" {
  source = "../../../modules/proxmox/access"

  secrets_kv_mount = local.secrets_kv_mount
  secret_prefix    = local.secret_prefix
  pools            = local.pools
  pool_memberships = local.pool_memberships
  user_acls        = local.user_acls
  tokens           = local.tokens
  oidc_admin_email = module.contracts.cloudflare_owner_email
}

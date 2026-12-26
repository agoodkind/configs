# This file wires global contracts, vp6670 host metadata, vault lookup, and proxmox/access module for proxmox/access/vp6670.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "host_inventory" {
  source = "../../../hosts/vp6670/host"
}

module "vault" {
  source = "../../../modules/contracts/vaults/proxmox_vp6670"
}

locals {
  access_api_token = format(
    local.token_format,
    module.contracts.proxmox_access_token_principal,
    ephemeral.onepassword_item.proxmox_access_api_token.password,
  )
}

module "access" {
  source = "../../../modules/proxmox/access"

  vault_id         = module.vault.id
  pools            = local.pools
  pool_memberships = local.pool_memberships
  user_acls        = local.user_acls
  tokens           = local.tokens
}

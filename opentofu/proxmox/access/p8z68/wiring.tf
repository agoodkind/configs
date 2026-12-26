# This file wires global contracts, p8z68 host metadata, vault lookup, and proxmox/access module for proxmox/access/p8z68.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "inventory" {
  source = "../../../hosts/p8z68"
}

module "vault" {
  source = "../../../modules/contracts/vaults/proxmox_p8z68_v_lx"
}

locals {
  api_endpoint = format(local.endpoint_format, module.inventory.host.api_endpoint)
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

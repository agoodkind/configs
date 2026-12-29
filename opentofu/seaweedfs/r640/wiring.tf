# This file defines module calls that seaweedfs/r640 uses to load shared contracts, r640 inventory, and platform/seaweedfs.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "inventory" {
  source = "../../hosts/collingwood/r640/guests"
}

locals {
  secrets_kv_mount  = module.secrets_contracts.kv_mount
  vault_role_id     = trimspace(var.vault_role_id)
  vault_secret_id   = trimspace(var.vault_secret_id)
  proxmox_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
}

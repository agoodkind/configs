# This file defines module calls that seaweedfs/r640 uses to load r640 inventory, vault contracts, and platform/seaweedfs.

module "inventory" {
  source = "../../hosts/r640/guests"
}

module "vault_proxmox_r640" {
  source = "../../modules/contracts/vaults/proxmox_r640"
}

module "vault_seaweedfs_prod" {
  source = "../../modules/contracts/vaults/seaweedfs_prod"
}

module "seaweedfs" {
  source            = "../../modules/platform/seaweedfs"
  guest             = local.seaweedfs
  identities        = local.s3_identities
  s3_config_version = local.s3_config_version
}

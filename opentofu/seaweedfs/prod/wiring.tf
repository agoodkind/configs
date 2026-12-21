# This file defines module calls that seaweedfs/prod uses to load shared contracts and apply platform/seaweedfs.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "inventory" {
  source = "../../hosts/vp6670/guests"
}

module "vault_proxmox_vp6670" {
  source = "../../modules/contracts/vaults/proxmox_vp6670"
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

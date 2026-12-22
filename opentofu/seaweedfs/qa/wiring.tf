# This file defines module calls that seaweedfs/qa uses to load shared contracts and apply platform/seaweedfs.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "inventory" {
  source = "../../hosts/p8z68"
}

module "vault_proxmox_p8z68_v_lx" {
  source = "../../modules/contracts/vaults/proxmox_p8z68_v_lx"
}

module "vault_seaweedfs_qa" {
  source = "../../modules/contracts/vaults/seaweedfs_qa"
}

module "seaweedfs" {
  source            = "../../modules/platform/seaweedfs"
  guest             = local.seaweedfs
  identities        = local.s3_identities
  s3_config_version = local.s3_config_version

  depends_on = [pveguest_file.state_directory]
}

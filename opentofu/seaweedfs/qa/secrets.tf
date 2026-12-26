# This file defines ephemeral 1Password items that seaweedfs/qa reads to authenticate with Proxmox and configure S3 identities.

locals {
  proxmox_pool_token_title     = "opentofu-pool-storage-token"
  proxmox_pool_token_principal = "opentofu@pve!pool-storage"
}

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_p8z68_v_lx.id
  title = local.proxmox_pool_token_title
}

ephemeral "onepassword_item" "s3_access_key" {
  vault = module.vault_seaweedfs_qa.id
  title = "s3-access-key"
}

ephemeral "onepassword_item" "s3_secret_key" {
  vault = module.vault_seaweedfs_qa.id
  title = "s3-secret-key"
}

ephemeral "onepassword_item" "tack_tidb_qa_s3_access_key" {
  vault = module.vault_seaweedfs_qa.id
  title = "tack-tidb-qa-s3-access-key"
}

ephemeral "onepassword_item" "tack_tidb_qa_s3_secret_key" {
  vault = module.vault_seaweedfs_qa.id
  title = "tack-tidb-qa-s3-secret-key"
}

# This file defines ephemeral 1Password items that seaweedfs/prod reads to authenticate with Proxmox and configure S3 identities.

locals {
  proxmox_pool_token_title     = "opentofu-pool-storage-token"
  proxmox_pool_token_principal = "opentofu@pve!pool-storage"
}

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = local.proxmox_pool_token_title
}

ephemeral "onepassword_item" "s3_access_key" {
  vault = module.vault_seaweedfs_prod.id
  title = "s3-access-key"
}

ephemeral "onepassword_item" "s3_secret_key" {
  vault = module.vault_seaweedfs_prod.id
  title = "s3-secret-key"
}

ephemeral "onepassword_item" "tack_tidb_prod_s3_access_key" {
  vault = module.vault_seaweedfs_prod.id
  title = "tack-tidb-prod-s3-access-key"
}

ephemeral "onepassword_item" "tack_tidb_prod_s3_secret_key" {
  vault = module.vault_seaweedfs_prod.id
  title = "tack-tidb-prod-s3-secret-key"
}

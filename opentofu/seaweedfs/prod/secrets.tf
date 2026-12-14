# This file defines ephemeral 1Password items that seaweedfs/prod reads to authenticate with Proxmox and configure S3 identities.

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.contracts.onepassword_vaults[local.host.vault]
  title = "api-token"
}

ephemeral "onepassword_item" "s3_access_key" {
  vault = module.contracts.onepassword_vaults.seaweedfs_prod
  title = "s3-access-key"
}

ephemeral "onepassword_item" "s3_secret_key" {
  vault = module.contracts.onepassword_vaults.seaweedfs_prod
  title = "s3-secret-key"
}

ephemeral "onepassword_item" "tack_tidb_prod_s3_access_key" {
  vault = module.contracts.onepassword_vaults.seaweedfs_prod
  title = "tack-tidb-prod-s3-access-key"
}

ephemeral "onepassword_item" "tack_tidb_prod_s3_secret_key" {
  vault = module.contracts.onepassword_vaults.seaweedfs_prod
  title = "tack-tidb-prod-s3-secret-key"
}

ephemeral "onepassword_item" "tack_tidb_qa_s3_access_key" {
  vault = module.contracts.onepassword_vaults.seaweedfs_qa
  title = "tack-tidb-qa-s3-access-key"
}

ephemeral "onepassword_item" "tack_tidb_qa_s3_secret_key" {
  vault = module.contracts.onepassword_vaults.seaweedfs_qa
  title = "tack-tidb-qa-s3-secret-key"
}

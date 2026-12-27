# This file defines ephemeral OpenBao secrets that seaweedfs/prod reads to authenticate with Proxmox and configure S3 identities.

locals {
  proxmox_api_token_path            = "proxmox_vp6670/opentofu-pool-storage-token"
  s3_access_key_path                = "seaweedfs_prod/s3-access-key"
  s3_secret_key_path                = "seaweedfs_prod/s3-secret-key"
  tack_tidb_prod_s3_access_key_path = "seaweedfs_prod/tack-tidb-prod-s3-access-key"
  tack_tidb_prod_s3_secret_key_path = "seaweedfs_prod/tack-tidb-prod-s3-secret-key"
}

ephemeral "vault_kv_secret_v2" "proxmox_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_api_token_path
}

ephemeral "vault_kv_secret_v2" "s3_access_key" {
  mount = local.secrets_kv_mount
  name  = local.s3_access_key_path
}

ephemeral "vault_kv_secret_v2" "s3_secret_key" {
  mount = local.secrets_kv_mount
  name  = local.s3_secret_key_path
}

ephemeral "vault_kv_secret_v2" "tack_tidb_prod_s3_access_key" {
  mount = local.secrets_kv_mount
  name  = local.tack_tidb_prod_s3_access_key_path
}

ephemeral "vault_kv_secret_v2" "tack_tidb_prod_s3_secret_key" {
  mount = local.secrets_kv_mount
  name  = local.tack_tidb_prod_s3_secret_key_path
}

# This file defines ephemeral OpenBao secrets that seaweedfs/collingwood reads for Proxmox authentication and discovered S3 identities.

locals {
  vp6670_api_token_path = "proxmox_vp6670/opentofu-pool-storage-token"
  r640_api_token_path   = "proxmox_r640/opentofu-pool-storage-token"
}

ephemeral "vault_kv_secret_v2" "vp6670_api_token" {
  mount = local.secrets_kv_mount
  name  = local.vp6670_api_token_path
}

ephemeral "vault_kv_secret_v2" "r640_api_token" {
  mount = local.secrets_kv_mount
  name  = local.r640_api_token_path
}

ephemeral "vault_kv_secret_v2" "identity_access_key" {
  for_each = local.discovered_identities

  mount = local.secrets_kv_mount
  name  = each.value.access_key_path
}

ephemeral "vault_kv_secret_v2" "identity_secret_key" {
  for_each = local.discovered_identities

  mount = local.secrets_kv_mount
  name  = each.value.secret_key_path
}

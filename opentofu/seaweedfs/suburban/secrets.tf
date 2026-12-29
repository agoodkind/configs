# This file defines ephemeral OpenBao secrets that seaweedfs/suburban reads for Proxmox authentication, Suburban storage K3s authentication, and discovered S3 identities.

locals {
  proxmox_api_token_path  = "proxmox_p8z68_v_lx/opentofu-pool-storage-token"
  k8s_deployer_token_path = "kubernetes_storage_suburban/seaweedfs-deployer-token"
}

ephemeral "vault_kv_secret_v2" "proxmox_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_api_token_path
}

ephemeral "vault_kv_secret_v2" "k8s_deployer_token" {
  mount = local.secrets_kv_mount
  name  = local.k8s_deployer_token_path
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

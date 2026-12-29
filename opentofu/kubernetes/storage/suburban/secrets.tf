# This file reads a Proxmox storage pool token and generates a K3s cluster server token persisted in OpenBao for kubernetes/storage/suburban.

locals {
  proxmox_api_token_path       = "proxmox_p8z68_v_lx/opentofu-pool-storage-token"
  k3s_server_token_secret_path = "kubernetes_storage_suburban/k3s-server-token"
  k3s_server_token_length      = 48
  k3s_server_token_special     = false
  k3s_server_token_version     = 1
}

ephemeral "vault_kv_secret_v2" "proxmox_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_api_token_path
}

ephemeral "random_password" "k3s_server_token" {
  length  = local.k3s_server_token_length
  special = local.k3s_server_token_special
}

resource "vault_kv_secret_v2" "k3s_server_token" {
  mount                = local.secrets_kv_mount
  name                 = local.k3s_server_token_secret_path
  data_json_wo         = local.k3s_server_token_payload
  data_json_wo_version = local.k3s_server_token_version
}

# This file reads Proxmox storage pool tokens and generates a K3s cluster server token persisted in OpenBao for kubernetes/storage/collingwood.

locals {
  proxmox_r640_api_token_path   = "proxmox_collingwood_r640_1/opentofu-pool-storage-token"
  proxmox_vp6670_api_token_path = "proxmox_collingwood_vp6670_1/opentofu-pool-storage-token"
  k3s_server_token_secret_path  = "kubernetes_storage_collingwood/k3s-server-token"
  cluster_admin_cert_path       = "kubernetes_storage_collingwood/cluster-admin-client-certificate"
  cluster_admin_key_path        = "kubernetes_storage_collingwood/cluster-admin-client-key"
  deployer_token_secret_path    = "kubernetes_storage_collingwood/seaweedfs-deployer-token"
  deployer_token_secret_version = 2
  k3s_server_token_length       = 48
  k3s_server_token_special      = false
  k3s_server_token_version      = 1
}

ephemeral "vault_kv_secret_v2" "proxmox_r640_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_r640_api_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_vp6670_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_vp6670_api_token_path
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

ephemeral "vault_kv_secret_v2" "k3s_server_token" {
  mount = local.secrets_kv_mount
  name  = local.k3s_server_token_secret_path
}

ephemeral "vault_kv_secret_v2" "cluster_admin_client_certificate" {
  mount = local.secrets_kv_mount
  name  = local.cluster_admin_cert_path
}

ephemeral "vault_kv_secret_v2" "cluster_admin_client_key" {
  mount = local.secrets_kv_mount
  name  = local.cluster_admin_key_path
}

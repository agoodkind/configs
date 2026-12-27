# This file reads ephemeral OpenBao credentials that kubernetes/tack-prod/collingwood uses to configure K3s servers, etcd snapshots, container registry access, and cluster-admin Kubernetes API authentication.

locals {
  proxmox_api_token_path                = "proxmox_vp6670/opentofu-pool-kubernetes-token"
  proxmox_r640_api_token_path           = "proxmox_r640/opentofu-pool-kubernetes-token"
  proxmox_storage_api_token_path        = "proxmox_vp6670/opentofu-pool-storage-token"
  s3_access_key_path                    = "seaweedfs_prod/s3-access-key"
  s3_secret_key_path                    = "seaweedfs_prod/s3-secret-key"
  k3s_server_token_path                 = "kubernetes_tack_prod_collingwood/k3s-server-token"
  ghcr_pull_token_path                  = "kubernetes_tack_prod_collingwood/ghcr-pull-token"
  cluster_admin_client_certificate_path = "kubernetes_tack_prod_collingwood/cluster-admin-client-certificate"
  cluster_admin_client_key_path         = "kubernetes_tack_prod_collingwood/cluster-admin-client-key"
  deployer_token_secret_prefix          = "kubernetes_tack_prod"
}

ephemeral "vault_kv_secret_v2" "proxmox_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_api_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_r640_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_r640_api_token_path
}

ephemeral "vault_kv_secret_v2" "proxmox_storage_api_token" {
  mount = local.secrets_kv_mount
  name  = local.proxmox_storage_api_token_path
}

ephemeral "vault_kv_secret_v2" "s3_access_key" {
  mount = local.secrets_kv_mount
  name  = local.s3_access_key_path
}

ephemeral "vault_kv_secret_v2" "s3_secret_key" {
  mount = local.secrets_kv_mount
  name  = local.s3_secret_key_path
}

ephemeral "vault_kv_secret_v2" "k3s_server_token" {
  mount = local.secrets_kv_mount
  name  = local.k3s_server_token_path
}

ephemeral "vault_kv_secret_v2" "ghcr_pull_token" {
  mount = local.secrets_kv_mount
  name  = local.ghcr_pull_token_path
}

ephemeral "vault_kv_secret_v2" "cluster_admin_client_certificate" {
  mount = local.secrets_kv_mount
  name  = local.cluster_admin_client_certificate_path
}

ephemeral "vault_kv_secret_v2" "cluster_admin_client_key" {
  mount = local.secrets_kv_mount
  name  = local.cluster_admin_client_key_path
}

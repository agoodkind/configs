# This file reads ephemeral OpenBao credentials that kubernetes/tack-qa/suburban uses to configure K3s servers, etcd snapshots, container registry access, and cluster-admin Kubernetes API authentication.

locals {
  proxmox_api_token_path                = "proxmox_suburban_p8z68_1/opentofu-pool-kubernetes-token"
  s3_access_key_path                    = "seaweedfs_qa/s3-access-key"
  s3_secret_key_path                    = "seaweedfs_qa/s3-secret-key"
  k3s_server_token_path                 = "kubernetes_tack_qa/k3s-server-token"
  ghcr_pull_token_path                  = "kubernetes_tack_qa/ghcr-pull-token"
  cluster_admin_client_certificate_path = "kubernetes_tack_qa/cluster-admin-client-certificate"
  cluster_admin_client_key_path         = "kubernetes_tack_qa/cluster-admin-client-key"
  deployer_token_secret_prefix          = "kubernetes_tack_qa"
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

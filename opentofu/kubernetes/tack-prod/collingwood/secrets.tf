# This file reads ephemeral 1Password credentials that kubernetes/tack-prod/collingwood uses to configure K3s servers, etcd snapshots, container registry access, and cluster-admin Kubernetes API authentication.

locals {
  proxmox_pool_token_title         = "opentofu-pool-kubernetes-token"
  proxmox_storage_pool_token_title = "opentofu-pool-storage-token"
}

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = local.proxmox_pool_token_title
}

ephemeral "onepassword_item" "proxmox_r640_api_token" {
  vault = module.vault_proxmox_r640.id
  title = local.proxmox_pool_token_title
}

ephemeral "onepassword_item" "proxmox_storage_api_token" {
  vault = module.vault_proxmox_vp6670.id
  title = local.proxmox_storage_pool_token_title
}

ephemeral "onepassword_item" "s3_access_key" {
  vault = module.vault_seaweedfs_prod.id
  title = "s3-access-key"
}

ephemeral "onepassword_item" "s3_secret_key" {
  vault = module.vault_seaweedfs_prod.id
  title = "s3-secret-key"
}

ephemeral "onepassword_item" "k3s_server_token" {
  vault = module.vault_kubernetes_tack_prod_collingwood.id
  title = "k3s-server-token"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.vault_kubernetes_tack_prod_collingwood.id
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "cluster_admin_client_certificate" {
  vault = module.vault_kubernetes_tack_prod_collingwood.id
  title = "cluster-admin-client-certificate"
}

ephemeral "onepassword_item" "cluster_admin_client_key" {
  vault = module.vault_kubernetes_tack_prod_collingwood.id
  title = "cluster-admin-client-key"
}

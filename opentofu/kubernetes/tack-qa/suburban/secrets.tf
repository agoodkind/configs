# This file reads ephemeral 1Password credentials that kubernetes/tack-qa/suburban uses to configure K3s servers, etcd snapshots, container registry access, and cluster-admin Kubernetes API authentication.

locals {
  proxmox_pool_token_title     = "opentofu-pool-kubernetes-token"
  proxmox_pool_token_principal = "opentofu@pve!pool-kubernetes"
}

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_p8z68_v_lx.id
  title = local.proxmox_pool_token_title
}

ephemeral "onepassword_item" "s3_access_key" {
  vault = module.vault_seaweedfs_qa.id
  title = "s3-access-key"
}

ephemeral "onepassword_item" "s3_secret_key" {
  vault = module.vault_seaweedfs_qa.id
  title = "s3-secret-key"
}

ephemeral "onepassword_item" "k3s_server_token" {
  vault = module.vault_kubernetes_tack_qa.id
  title = "k3s-server-token"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.vault_kubernetes_tack_qa.id
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "cluster_admin_client_certificate" {
  vault = module.vault_kubernetes_tack_qa.id
  title = "cluster-admin-client-certificate"
}

ephemeral "onepassword_item" "cluster_admin_client_key" {
  vault = module.vault_kubernetes_tack_qa.id
  title = "cluster-admin-client-key"
}

locals {
  token_separator = "="
  api_token       = "${local.proxmox_pool_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_api_token.password}"
}

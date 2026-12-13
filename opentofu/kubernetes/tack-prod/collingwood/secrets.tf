# This file reads ephemeral 1Password credentials that kubernetes/tack-prod/collingwood uses to configure K3s servers, etcd snapshots, container registry access, and cluster-admin Kubernetes API authentication.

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

ephemeral "onepassword_item" "k3s_server_token" {
  vault = module.contracts.onepassword_vaults.kubernetes_tack_prod_collingwood
  title = "k3s-server-token"
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = module.contracts.onepassword_vaults.kubernetes_tack_prod_collingwood
  title = "ghcr-pull-token"
}

ephemeral "onepassword_item" "cluster_admin_client_certificate" {
  vault = module.contracts.onepassword_vaults.kubernetes_tack_prod_collingwood
  title = "cluster-admin-client-certificate"
}

ephemeral "onepassword_item" "cluster_admin_client_key" {
  vault = module.contracts.onepassword_vaults.kubernetes_tack_prod_collingwood
  title = "cluster-admin-client-key"
}

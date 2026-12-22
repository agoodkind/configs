# This file reads ephemeral 1Password credentials that kubernetes/tack-qa/suburban uses to configure the initial K3s server, etcd snapshots, and registry access.

ephemeral "onepassword_item" "proxmox_api_token" {
  vault = module.vault_proxmox_p8z68_v_lx.id
  title = "api-token"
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

locals {
  token_separator = "="
  api_token       = "${module.contracts.proxmox_token_principal}${local.token_separator}${ephemeral.onepassword_item.proxmox_api_token.password}"
}

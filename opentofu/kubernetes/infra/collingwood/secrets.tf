# This file looks up 1Password Business vaults by name and reads ephemeral credentials that kubernetes/infra/collingwood supplies to Proxmox and K3s.

locals {
  cluster_vault_name      = "kubernetes_infra_collingwood"
  proxmox_api_token_title = "api-token"
  k3s_server_token_title  = "k3s-server-token"
  ghcr_pull_token_title   = "ghcr-pull-token"
  lookup_default          = null
}

data "onepassword_vault" "cluster" {
  name = local.cluster_vault_name
}

data "onepassword_vault" "proxmox" {
  for_each = local.host_vault_names
  name     = each.value
}

ephemeral "onepassword_item" "proxmox_api_token" {
  for_each = local.proxmox_vault_ids
  vault    = each.value
  title    = local.proxmox_api_token_title
}

ephemeral "onepassword_item" "k3s_server_token" {
  vault = data.onepassword_vault.cluster.uuid
  title = local.k3s_server_token_title
}

ephemeral "onepassword_item" "ghcr_pull_token" {
  vault = data.onepassword_vault.cluster.uuid
  title = local.ghcr_pull_token_title
}

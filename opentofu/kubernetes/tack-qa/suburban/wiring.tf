# This file wires contract and K3s modules that kubernetes/tack-qa/suburban uses to bootstrap the initial Suburban QA K3s server.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "inventory" {
  source = "../../../hosts/p8z68"
}

module "site" {
  source      = "../../../sites/suburban"
  root_domain = module.contracts.root_domain
}

module "vault_proxmox_p8z68_v_lx" {
  source = "../../../modules/contracts/vaults/proxmox_p8z68_v_lx"
}

module "vault_seaweedfs_qa" {
  source = "../../../modules/contracts/vaults/seaweedfs_qa"
}

module "vault_kubernetes_tack_qa" {
  source = "../../../modules/contracts/vaults/kubernetes_tack_qa"
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  servers           = local.k3s_servers
  initial_server    = local.k3s_initial_server
  tls_sans          = local.k3s_tls_sans
  k3s_artifact      = local.k3s_artifact
  cluster_network   = local.k3s_cluster_network
  snapshots_enabled = local.k3s_snapshots_enabled
  snapshot          = local.k3s_snapshot
  snapshot_credentials = {
    access_key = ephemeral.onepassword_item.s3_access_key.password
    secret_key = ephemeral.onepassword_item.s3_secret_key.password
  }
  snapshot_credentials_version = local.k3s_snapshot_credentials_version
  server_token                 = ephemeral.onepassword_item.k3s_server_token.password
  server_token_version         = local.k3s_server_token_version
  registry_credentials = {
    username = local.k3s_registry_username
    token    = ephemeral.onepassword_item.ghcr_pull_token.password
  }
  registry_credentials_version = local.k3s_registry_credentials_version
}

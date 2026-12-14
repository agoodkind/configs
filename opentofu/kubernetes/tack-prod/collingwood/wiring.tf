# This file wires contract, K3s, and Tack cluster modules that kubernetes/tack-prod/collingwood connects using definitions from hosts.tf, k3s.tf, and secrets.tf.

module "contracts" {
  source = "../../../modules/contracts"
}

module "cluster_contract" {
  source = "../../../modules/contracts/kubernetes/tack-prod/collingwood"

  vmnet_domain = module.contracts.sites.collingwood.networks.vmnet.domain
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  servers           = local.k3s_servers
  initial_server    = local.k3s_initial_server
  ca_hash           = local.k3s_ca_hash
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

module "tack_cluster" {
  source = "../../../modules/tack/cluster"

  deployer_token_vault_id = module.contracts.onepassword_vaults.kubernetes_tack_prod
  deployer_token_title    = local.deployer_token_title
}

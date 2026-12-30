# This file wires contract, K3s, and Tack cluster modules that kubernetes/tack-qa/suburban connects using definitions from hosts.tf, k3s.tf, and secrets.tf.

module "contracts" {
  source = "../../../modules/contracts/global"
}

module "inventory" {
  source = "../../../hosts/suburban/p8z68"
}

module "site" {
  source      = "../../../sites/suburban"
  root_domain = module.contracts.root_domain
}

module "secrets_contracts" {
  source      = "../../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "cluster_contract" {
  source = "../../../modules/contracts/kubernetes/tack-qa/suburban"

  vmnet_domain = module.site.networks.vmnet.domain
}

module "seaweedfs_contract" {
  source = "../../../modules/contracts/seaweedfs/qa"

  vmnet_domain = module.site.networks.vmnet.domain
}

locals {
  secrets_kv_mount                 = module.secrets_contracts.kv_mount
  vault_role_id                    = trimspace(var.vault_role_id)
  vault_secret_id                  = trimspace(var.vault_secret_id)
  api_token                        = trimspace(tostring(ephemeral.vault_kv_secret_v2.proxmox_api_token.data.value))
  s3_access_key                    = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_access_key.data.value))
  s3_secret_key                    = trimspace(tostring(ephemeral.vault_kv_secret_v2.s3_secret_key.data.value))
  k3s_server_token                 = trimspace(tostring(ephemeral.vault_kv_secret_v2.k3s_server_token.data.value))
  ghcr_pull_token                  = trimspace(tostring(ephemeral.vault_kv_secret_v2.ghcr_pull_token.data.value))
  cluster_admin_client_certificate = tostring(ephemeral.vault_kv_secret_v2.cluster_admin_client_certificate.data.value)
  cluster_admin_client_key         = tostring(ephemeral.vault_kv_secret_v2.cluster_admin_client_key.data.value)
  k3s_snapshot_endpoint            = format(local.k3s_snapshot_endpoint_format, module.seaweedfs_contract.hostname, local.k3s_snapshot_port)
  fdb_backup_host                  = module.seaweedfs_contract.hostname
}

module "k3s" {
  source = "../../../modules/platform/k3s"

  depends_on = [pveguest_file.runtime_unit]

  servers           = local.k3s_servers
  initial_server    = local.k3s_initial_server
  ca_hash           = local.k3s_ca_hash
  tls_sans          = local.k3s_tls_sans
  k3s_artifact      = local.k3s_artifact
  cluster_network   = local.k3s_cluster_network
  snapshots_enabled = local.k3s_snapshots_enabled
  snapshot          = local.k3s_snapshot
  snapshot_credentials = {
    access_key = local.s3_access_key
    secret_key = local.s3_secret_key
  }
  snapshot_credentials_version = local.k3s_snapshot_credentials_version
  server_token                 = local.k3s_server_token
  server_token_version         = local.k3s_server_token_version
  registry_credentials = {
    username = local.k3s_registry_username
    token    = local.ghcr_pull_token
  }
  registry_credentials_version = local.k3s_registry_credentials_version
}

module "tack_cluster" {
  source = "../../../modules/tack/cluster"

  secrets_kv_mount            = local.secrets_kv_mount
  secret_prefix               = local.deployer_token_secret_prefix
  deployer_token_title        = local.deployer_token_title
  tidb_operator_chart_version = local.tidb_operator_chart_version
  fdb_backup                  = local.fdb_backup
  fdb_backup_credentials = {
    access_key = local.s3_access_key
    secret_key = local.s3_secret_key
  }

  depends_on = [module.k3s]
}

module "otel_agent" {
  source = "../../../modules/kubernetes/otel-agent"

  cluster_name      = local.otel_agent_cluster_name
  scrape_namespaces = [local.otel_agent_scrape_namespace]

  depends_on = [module.tack_cluster]
}

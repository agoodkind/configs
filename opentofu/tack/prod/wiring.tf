# This file wires shared contracts and workloads modules that tack/prod deploys.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "seaweedfs_contract" {
  source = "../../modules/contracts/seaweedfs/prod"

  vmnet_domain = module.site.networks.vmnet.domain
}

module "site" {
  source      = "../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "cluster_contract" {
  source = "../../modules/contracts/kubernetes/tack-prod/collingwood"

  vmnet_domain = module.site.networks.vmnet.domain
}

module "tack_application_contract" {
  source = "../../modules/configuration/tack/application"
}

module "workloads" {
  source = "../../modules/tack/workloads"

  namespace                       = local.tack_namespace
  chart_repository                = local.tack_chart_repository
  chart_version                   = local.tack_chart_version
  storage_class                   = local.storage_class_name
  tidb                            = local.tack_tidb
  tidb_backup_credentials         = local.tack_tidb_backup_credentials
  kafka                           = local.tack_kafka
  foundationdb                    = local.tack_foundationdb
  foundationdb_backup_credentials = local.tack_foundationdb_backup_credentials
  opensearch                      = local.tack_opensearch
  opensearch_runtime_password     = local.tack_opensearch_runtime_password
  application                     = local.tack_application
  app_secret_data                 = local.tack_app_secret_data
  consumer_secret_data            = local.tack_consumer_secret_data
}

locals {
  secrets_kv_mount   = module.secrets_contracts.kv_mount
  vault_role_id      = trimspace(var.vault_role_id)
  vault_secret_id    = trimspace(var.vault_secret_id)
  k8s_deployer_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.k8s_deployer_token.data.value))
  ghcr_pull_token    = trimspace(tostring(ephemeral.vault_kv_secret_v2.ghcr_pull_token.data.value))
}

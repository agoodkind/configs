# This file wires shared contracts and workloads modules that tack/prod deploys.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "inventory" {
  source = "../../hosts/vp6670"
}

module "site" {
  source      = "../../sites/collingwood"
  root_domain = module.contracts.root_domain
}

module "vault_proxmox_vp6670" {
  source = "../../modules/contracts/vaults/proxmox_vp6670"
}

module "vault_kubernetes_tack_prod" {
  source = "../../modules/contracts/vaults/kubernetes_tack_prod"
}

module "vault_tack_prod" {
  source = "../../modules/contracts/vaults/tack_prod"
}

module "vault_seaweedfs_prod" {
  source = "../../modules/contracts/vaults/seaweedfs_prod"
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

  depends_on = [pveguest_systemd_unit.kafka_listener]
}

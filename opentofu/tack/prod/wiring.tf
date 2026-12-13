# This file wires contract and Tack application modules that tack/prod connects using definitions from hosts.tf, application.tf, and secrets.tf.

module "contracts" {
  source = "../../modules/contracts"
}

module "cluster_contract" {
  source = "../../modules/contracts/kubernetes/tack-prod/collingwood"

  vmnet_domain = module.contracts.sites.collingwood.networks.vmnet.domain
}

module "tack_application" {
  source = "../../modules/tack/application"

  guest                = local.k3s_server
  identity             = local.tack_application_identity
  cluster_ip           = local.tack_application_cluster_ip
  application_replicas = local.tack_application_replicas
  application_strategy = local.tack_application_strategy
  application          = local.tack_application_config
  application_secrets = {
    database_url       = ephemeral.onepassword_item.database_url.password
    audit_operator_dsn = ephemeral.onepassword_item.audit_operator_dsn.password
    search_password    = ephemeral.onepassword_item.search_password.password
    search_cursor_key  = ephemeral.onepassword_item.search_cursor_key.password
    search_ca          = ephemeral.onepassword_item.search_ca.file[0].content
    fdb_bootstrap      = ephemeral.onepassword_item.fdb_bootstrap.file[0].content
  }
  application_secret_versions = local.tack_application_secret_versions

  depends_on = [pveguest_systemd_unit.kafka_listener]
}

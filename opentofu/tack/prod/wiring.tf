# This file wires shared contracts and cluster configuration modules that tack/prod connects across application and release files.

module "contracts" {
  source = "../../modules/contracts"
}

module "cluster_contract" {
  source = "../../modules/contracts/kubernetes/tack-prod/collingwood"

  vmnet_domain = module.contracts.sites.collingwood.networks.vmnet.domain
}

module "tack_application_contract" {
  source = "../../modules/configuration/tack/application"
}

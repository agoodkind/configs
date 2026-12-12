# This file defines shared contracts and Suburban host lookups that suburban/clyde uses to configure Clyde containers.

module "suburban_config" {
  source = "../../modules/configuration/hosts/suburban"
}

module "contracts" {
  source = "../../modules/contracts"
}

module "suburban_hypervisor" {
  source = "../../modules/configuration/services/suburban_hypervisor"
}

locals {
  shared_vars             = module.contracts.shared_vars
  suburban_hypervisor     = module.suburban_hypervisor.value
  proxmox_token_principal = module.contracts.proxmox_token_principal
}

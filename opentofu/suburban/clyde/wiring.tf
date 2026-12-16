# This file wires shared modules that suburban/clyde uses to configure provider credentials while detaching Clyde resources.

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
  suburban_hypervisor     = module.suburban_hypervisor.value
  proxmox_token_principal = module.contracts.proxmox_token_principal
}

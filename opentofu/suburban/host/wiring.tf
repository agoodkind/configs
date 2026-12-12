# This file defines shared contracts and Suburban host lookups that suburban/host uses to configure Suburban hypervisor.

module "contracts" {
  source = "../../modules/contracts"
}

module "suburban_config" {
  source = "../../modules/configuration/hosts/suburban"
}

module "suburban_hypervisor" {
  source = "../../modules/configuration/services/suburban_hypervisor"
}

module "vmbr1_suburban" {
  source = "../../modules/configuration/services/vmbr1_suburban"
}

locals {
  shared_vars             = module.contracts.shared_vars
  suburban_hypervisor     = module.suburban_hypervisor.value
  vmbr1_suburban          = module.vmbr1_suburban.value
  proxmox_token_principal = module.contracts.proxmox_token_principal
}

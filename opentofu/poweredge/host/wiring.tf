# This file defines shared contracts and PowerEdge host lookups that poweredge/host uses to configure PowerEdge hypervisor.

module "contracts" {
  source = "../../modules/contracts"
}

module "poweredge_hypervisor" {
  source = "../../modules/poweredge/services/poweredge_hypervisor"
}

locals {
  shared_vars             = module.contracts.shared_vars
  host                    = module.poweredge_hypervisor.value
  proxmox_token_principal = module.contracts.proxmox_token_principal
}

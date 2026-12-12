# This file defines shared contracts, PowerEdge host lookups, and external cloudflared file imports that poweredge/host uses to configure PowerEdge hypervisor.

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
  cloudflared_repository  = file("${path.module}/../../modules/poweredge/cloudflared/cloudflared.list")
  cloudflared_service     = file("${path.module}/../../modules/poweredge/cloudflared/cloudflared.service")
}

# This file defines shared contracts and PowerEdge host lookups that shared/cloudflare-dns uses to build Cloudflare DNS records.

module "contracts" {
  source = "../../modules/contracts"
}

module "poweredge_hypervisor" {
  source = "../../modules/poweredge/services/poweredge_hypervisor"
}

locals {
  poweredge_hypervisor = module.poweredge_hypervisor.value
  cloudflare_zone_ids  = module.contracts.cloudflare_zone_ids
}

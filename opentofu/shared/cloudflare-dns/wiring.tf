# This file wires shared contracts and host lookups that shared/cloudflare-dns uses to build Cloudflare DNS records.

module "contracts" {
  source = "../../modules/contracts"
}

module "poweredge_hypervisor" {
  source = "../../modules/poweredge/services/poweredge_hypervisor"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

locals {
  poweredge_hypervisor = module.poweredge_hypervisor.value
  cloudflare_zone_ids  = module.contracts.cloudflare_zone_ids
}

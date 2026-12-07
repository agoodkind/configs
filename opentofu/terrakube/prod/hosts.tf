module "contracts" {
  source = "../../modules/contracts"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

locals {
  inventory = module.contracts.hosts.vp6670
  host      = local.inventory.host
  terrakube = local.inventory.guests.terrakube
  k3s_servers = {
    terrakube = local.terrakube
  }
}

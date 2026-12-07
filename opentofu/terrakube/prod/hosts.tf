module "contracts" {
  source = "../../modules/contracts"
}

locals {
  inventory = module.contracts.hosts.vp6670
  host      = local.inventory.host
  terrakube = local.inventory.guests.terrakube
  k3s_servers = {
    terrakube = local.terrakube
  }
}

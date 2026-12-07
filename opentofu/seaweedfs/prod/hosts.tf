module "contracts" {
  source = "../../modules/contracts"
}

locals {
  inventory = module.contracts.hosts.vp6670
  host      = local.inventory.host
  seaweedfs = local.inventory.guests.seaweedfs
}

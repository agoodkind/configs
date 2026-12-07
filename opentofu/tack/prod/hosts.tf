module "contracts" {
  source = "../../modules/contracts"
}

locals {
  inventory  = module.contracts.hosts.vp6670
  host       = local.inventory.host
  kafka      = local.inventory.guests.tack-prod-001
  search     = local.inventory.guests.tack-search1
  seaweedfs  = local.inventory.guests.seaweedfs
  k3s_server = local.inventory.guests.tack-k3s-1
  k3s_servers = {
    tack-k3s-1 = local.inventory.guests.tack-k3s-1
    tack-k3s-2 = local.inventory.guests.tack-k3s-2
    tack-k3s-3 = local.inventory.guests.tack-k3s-3
  }
}

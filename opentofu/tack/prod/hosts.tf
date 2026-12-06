module "contracts" {
  source = "../../modules/contracts"
}

module "vp6670" {
  source = "../../hosts/vp6670"
}

locals {
  kafka      = module.vp6670.guests.tack-prod-001
  search     = module.vp6670.guests.tack-search1
  seaweedfs  = module.vp6670.guests.seaweedfs
  k3s_server = module.vp6670.guests.tack-k3s-1
  k3s_callers = [
    module.vp6670.guests.tack-k3s-1.address,
    module.vp6670.guests.tack-k3s-2.address,
    module.vp6670.guests.tack-k3s-3.address,
  ]
}

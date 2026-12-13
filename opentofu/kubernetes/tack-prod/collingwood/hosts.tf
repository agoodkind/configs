# This file defines host and K3s server guest lookups that kubernetes/tack-prod/collingwood passes into module wiring and provider setup.

locals {
  inventory = module.contracts.hosts.vp6670
  host      = local.inventory.host
  seaweedfs = local.inventory.guests.seaweedfs
  k3s_servers = {
    tack-k3s-1 = local.inventory.guests.tack-k3s-1
    tack-k3s-2 = local.inventory.guests.tack-k3s-2
    tack-k3s-3 = local.inventory.guests.tack-k3s-3
  }
}

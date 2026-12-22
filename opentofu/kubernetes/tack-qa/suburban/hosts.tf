# This file defines host, SeaweedFS, and K3s server guest lookups that kubernetes/tack-qa/suburban passes into module wiring and provider setup.

locals {
  inventory = module.inventory
  host      = local.inventory.host
  seaweedfs = local.inventory.guests.seaweedfs-qa
  k3s_servers = {
    tack-qa-k3s-1 = local.inventory.guests.tack-qa-k3s-1
    tack-qa-k3s-2 = local.inventory.guests.tack-qa-k3s-2
    tack-qa-k3s-3 = local.inventory.guests.tack-qa-k3s-3
  }
}

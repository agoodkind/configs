# This file defines host and guest lookups that tack/prod passes to application configuration and legacy LXC services.

locals {
  inventory  = module.contracts.hosts.vp6670
  host       = local.inventory.host
  kafka      = local.inventory.guests.tack-prod-001
  search     = local.inventory.guests.tack-search1
  k3s_server = local.inventory.guests.tack-k3s-1
}

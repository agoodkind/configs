# This file defines vp6670 and r640 host and K3s guest lookups that kubernetes/tack-prod/collingwood passes into module wiring and provider setup.

locals {
  inventory      = module.inventory
  host           = local.inventory.host
  r640_inventory = module.r640_inventory
  r640_host      = local.r640_inventory.host
  seaweedfs      = local.inventory.guests.seaweedfs
  k3s_servers = {
    tack-k3s-1 = local.inventory.guests.tack-k3s-1
    tack-k3s-2 = local.inventory.guests.tack-k3s-2
    tack-k3s-3 = local.inventory.guests.tack-k3s-3
  }
  k3s_agents = {
    tack-k3s-4 = local.r640_inventory.guests.tack-k3s-4
    tack-k3s-5 = local.r640_inventory.guests.tack-k3s-5
    tack-k3s-6 = local.r640_inventory.guests.tack-k3s-6
  }
  topology_zone_label = "topology.kubernetes.io/zone"
  vp6670_node_labels = {
    (local.topology_zone_label) = local.host.name
  }
  r640_node_labels = {
    (local.topology_zone_label)    = local.r640_host.name
    "storage.goodkind.io/nvme-hot" = "true"
  }
}

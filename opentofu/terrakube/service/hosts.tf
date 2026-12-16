# This file defines host inventory and K3s server locals that terrakube/service uses to place workloads.

locals {
  inventory = module.contracts.hosts.vp6670
  host      = local.inventory.host
  terrakube = local.inventory.guests.terrakube
  k3s_servers = {
    terrakube = local.terrakube
  }
}

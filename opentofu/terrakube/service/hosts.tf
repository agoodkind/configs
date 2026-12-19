# This file defines host and guest inventory lookups that terrakube/service passes to providers and modules.

locals {
  inventory = module.inventory
  host      = local.inventory.host
  terrakube = local.inventory.guests.terrakube
  k3s_servers = {
    terrakube = local.terrakube
  }
}

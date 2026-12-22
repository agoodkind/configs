# This file defines Proxmox host and guest locals that seaweedfs/qa reads from p8z68 inventory.

locals {
  inventory = module.inventory
  host      = local.inventory.host
  seaweedfs = local.inventory.guests.seaweedfs-qa
}

# This file defines Proxmox host and guest locals that seaweedfs/r640 reads from r640 guest inventory.

locals {
  inventory = module.inventory
  host      = local.inventory.host
  seaweedfs = local.inventory.guests.seaweedfs-r640
}

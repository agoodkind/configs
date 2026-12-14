# This file defines Proxmox host and guest locals that seaweedfs/prod reads from contracts inventory.

locals {
  inventory = module.contracts.hosts.vp6670
  host      = local.inventory.host
  seaweedfs = local.inventory.guests.seaweedfs
}

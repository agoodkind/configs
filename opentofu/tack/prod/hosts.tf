# This file resolves SeaweedFS guest and temporary Proxmox host inventory lookups that tack/prod uses for backups and Kafka unit teardown.

locals {
  inventory = module.inventory
  host      = local.inventory.host
  seaweedfs = local.inventory.guests.seaweedfs
}

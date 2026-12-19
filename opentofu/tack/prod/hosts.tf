# This file resolves Proxmox host and guest inventory lookups that tack/prod uses for Kafka, search, and legacy YugabyteDB addresses.

locals {
  inventory = module.inventory
  host      = local.inventory.host
  kafka     = local.inventory.guests.tack-prod-001
  search    = local.inventory.guests.tack-search1
  seaweedfs = local.inventory.guests.seaweedfs
}

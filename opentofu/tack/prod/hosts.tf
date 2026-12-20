# This file resolves SeaweedFS guest inventory lookups that tack/prod uses for database backups.

locals {
  inventory = module.inventory
  seaweedfs = local.inventory.guests.seaweedfs
}

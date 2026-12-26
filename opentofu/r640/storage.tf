# This file defines Proxmox directory and ZFS storage pools that r640 uses for installation images, snippets, and tiered guest disks.

locals {
  local_storage_id = "local"
  zfs_pools = {
    nvme_hot = {
      id         = "nvme-hot"
      zfs_pool   = "nvme-hot"
      mountpoint = "/nvme-hot"
    }
    ssd_warm = {
      id         = "ssd-warm"
      zfs_pool   = "ssd-warm"
      mountpoint = "/ssd-warm"
    }
    hdd_cold = {
      id         = "hdd-cold"
      zfs_pool   = "hdd-cold"
      mountpoint = "/mnt/cold_storage"
    }
  }
}

resource "proxmox_storage_directory" "local" {
  id      = local.local_storage_id
  path    = "/var/lib/vz"
  nodes   = []
  content = ["backup", "import", "iso", "snippets", "vztmpl"]
  shared  = false
  disable = false
}

resource "proxmox_storage_zfspool" "tier" {
  for_each = local.zfs_pools

  id             = each.value.id
  zfs_pool       = each.value.zfs_pool
  mountpoint     = each.value.mountpoint
  nodes          = [local.host.name]
  content        = ["images", "rootdir"]
  thin_provision = true
  disable        = false
}

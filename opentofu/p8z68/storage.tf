# This file defines Proxmox storage that p8z68 uses for installation files and guest disks.

resource "proxmox_storage_zfspool" "hdd" {
  provider = proxmox.suburban

  id             = "hdd-zfs"
  zfs_pool       = "hddpool"
  nodes          = [module.inventory.host.proxmox_node]
  content        = ["images", "rootdir"]
  blocksize      = "16k"
  thin_provision = true
  disable        = false
}

resource "proxmox_storage_directory" "local" {
  provider = proxmox.suburban

  id      = "local"
  path    = "/var/lib/vz"
  nodes   = []
  content = ["iso", "rootdir", "images", "backup", "vztmpl", "snippets", "import"]
  shared  = false
  disable = false
}

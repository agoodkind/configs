# This file defines local directory storage that xr11 manages in Proxmox for ISO images, backups, and templates.

locals {
  local_storage_id = "local"
}

resource "proxmox_storage_directory" "local" {
  id      = local.local_storage_id
  path    = "/var/lib/vz"
  nodes   = []
  content = ["backup", "import", "vztmpl", "iso"]
  shared  = false
  disable = false
}

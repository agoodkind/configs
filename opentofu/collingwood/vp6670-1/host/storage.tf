# This file defines local Proxmox directory storage settings that collingwood-vp6670-1-host manages for images, backups, and snippets.

resource "proxmox_storage_directory" "local" {
  id      = "local"
  path    = "/var/lib/vz"
  nodes   = []
  content = ["snippets", "iso", "backup", "vztmpl", "images", "rootdir", "import"]
  shared  = false
  disable = false
}

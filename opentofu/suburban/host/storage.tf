# This file defines Proxmox local storage directory configuration that suburban/host uses for templates, snippets, and images.

resource "proxmox_storage_directory" "local" {
  provider = proxmox.suburban

  id      = "local"
  path    = "/var/lib/vz"
  nodes   = []
  content = ["iso", "rootdir", "images", "backup", "vztmpl", "snippets", "import"]
  shared  = false
  disable = false
}

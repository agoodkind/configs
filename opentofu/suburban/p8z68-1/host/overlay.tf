# This file defines Proxmox overlay settings that p8z68 uses to configure host patches and roles.

locals {
  overlay_hosts = toset([module.inventory.host.name])
}

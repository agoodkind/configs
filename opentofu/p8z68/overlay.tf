# This file defines Proxmox overlay settings that p8z68 uses to configure host patches and roles.

locals {
  overlay_hosts = {
    (module.inventory.host.name) = {
      ssh_host    = module.inventory.host.management_ipv6
      remote_host = "[${module.inventory.host.management_ipv6}]"
    }
  }
}

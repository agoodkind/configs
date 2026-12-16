# This file defines Proxmox overlay settings that suburban/host uses to configure host patches and roles.

locals {
  overlay_hosts = {
    suburban = {
      ssh_host    = module.inventory.host.management_ipv6
      remote_host = "[${module.inventory.host.management_ipv6}]"
    }
  }
}

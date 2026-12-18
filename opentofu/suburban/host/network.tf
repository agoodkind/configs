# This file defines host identity, kernel settings and management bridge configuration for p8z68.

locals {
  hosts_file_path = "/etc/hosts"
}

resource "linux_sysctl" "host" {
  for_each = module.inventory.host.sysctls

  name  = each.value.name
  value = each.value.value
  file  = each.value.file
}

resource "proxmox_network_linux_bridge" "management" {
  provider  = proxmox.suburban
  node_name = module.inventory.host.proxmox_node
  name      = module.inventory.host.management_interface
  autostart = true
  address   = module.inventory.host.management_ipv4_cidr
  address6  = module.inventory.host.management_ipv6_cidr
}

resource "linux_file_line" "hosts" {
  for_each = module.inventory.host.hosts_entries

  path              = local.hosts_file_path
  line              = each.value.line
  match             = each.value.match
  remove_on_destroy = false
}

resource "linux_hostname" "host" {
  name = module.inventory.host.proxmox_node

  depends_on = [linux_file_line.hosts]
}

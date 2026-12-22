# This file defines sysctl, management network, hosts entry, hostname, DNS, and GRUB settings that xr11 manages on Proxmox hardware.

locals {
  grub_cmdline_linux_default = "systemd.show_status=1"
  hosts_file_path            = "/etc/hosts"
}

resource "linux_sysctl" "host" {
  for_each = local.host.sysctls
  name     = each.value.name
  value    = each.value.value
  file     = each.value.file
}

resource "pveguest_host_network_interface" "management" {
  node       = local.host.name
  name       = local.host.management_interface
  autostart  = true
  cidr       = local.host.management_ipv4_cidr
  cidr6      = local.host.management_ipv6_cidr
  gateway    = local.host.management_ipv4_gateway
  depends_on = [linux_sysctl.host]
}

resource "proxmox_network_applier" "management" {
  node_name  = local.host.name
  on_destroy = false
  triggers   = { interface = pveguest_host_network_interface.management.change_id }
}

resource "linux_file_line" "hosts" {
  for_each          = local.host.hosts_entries
  path              = local.hosts_file_path
  line              = each.value.line
  match             = each.value.match
  remove_on_destroy = false
}

resource "linux_hostname" "host" {
  name       = local.host.name
  depends_on = [linux_file_line.hosts]
}

resource "proxmox_virtual_environment_dns" "host" {
  node_name = local.host.name
  domain    = local.host.management_domain
  servers   = local.host.dns_servers
}

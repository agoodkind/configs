# This file defines host identity and network settings that vp6670 uses for management access.

locals {
  otel_host_site = "collingwood"
}

resource "pveguest_host_network_interface" "management" {
  node      = local.host.name
  name      = local.host.management_interface
  autostart = true
  cidr      = local.host.management_ipv4_cidr
  cidr6     = local.host.management_ipv6_cidr
  gateway   = local.host.management_ipv4_gateway

  depends_on = [module.network_access]
}

resource "linux_file_line" "hosts" {
  for_each          = local.host.hosts_entries
  path              = "/etc/hosts"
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

  depends_on = [module.network_access]
}

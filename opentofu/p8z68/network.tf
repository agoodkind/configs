# This file defines host identity, networking and address translation for p8z68.

locals {
  hosts_file_path       = "/etc/hosts"
  uplink_bridge         = "vmbr0"
  nftables_unit_name    = "nftables.service"
  node_dns_server_limit = 3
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
  reload    = false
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

resource "pveguest_host_network_bridge" "uplink" {
  node          = module.inventory.host.pveguest_node_key
  name          = local.uplink_bridge
  port          = "nic1"
  autostart     = true
  dhcp4         = true
  slaac         = true
  stp           = false
  forward_delay = 0
}

resource "pveguest_host_dhcp" "uplink" {
  node    = module.inventory.host.pveguest_node_key
  wait    = false
  use_dns = false
}

resource "pveguest_host_masquerade" "guests" {
  node           = module.inventory.host.pveguest_node_key
  interface      = local.uplink_bridge
  table_name     = "suburban_nat"
  ipv4_cidr      = module.contracts.sites.suburban.ipv4_prefix
  ipv6_cidr      = module.contracts.sites.suburban.ipv6_prefix
  conntrack_zone = 1
}

resource "linux_systemd_unit" "nftables" {
  name          = local.nftables_unit_name
  enabled       = true
  active        = true
  daemon_reload = true
  triggers      = local.nftables_unit_triggers
}

resource "proxmox_network_applier" "host" {
  provider   = proxmox.suburban
  node_name  = module.inventory.host.proxmox_node
  on_destroy = false
  triggers   = local.network_applier_triggers

  depends_on = [linux_sysctl.host]
}

resource "proxmox_virtual_environment_dns" "host" {
  provider  = proxmox.suburban
  node_name = module.inventory.host.proxmox_node
  domain    = module.inventory.host.management_domain
  servers   = local.node_dns_servers
}

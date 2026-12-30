# This file defines cloud-init network snippets, static guest interfaces, and systemd units that vp6670-infra manages on infrastructure virtual machines.

resource "proxmox_virtual_environment_file" "vm_network" {
  for_each     = local.inventory.qemu
  node_name    = local.host.name
  datastore_id = "local"
  content_type = "snippets"

  source_raw {
    file_name = each.value.network_snippet
    data      = each.value.netplan_yaml
  }
}

resource "pveguest_network_interface" "vm_eth0" {
  for_each    = local.inventory.qemu
  node        = local.host.name
  vmid        = each.value.vmid
  kind        = each.value.kind
  backend     = "netplan"
  name        = "eth0"
  mac         = each.value.mac
  phase       = "active"
  dhcp4       = false
  slaac       = false
  addresses   = each.value.netplan_addresses
  gateway4    = each.value.ipv4_gateway
  gateway6    = each.value.ipv6_gateway
  dns_servers = each.value.dns_servers
  depends_on  = [module.vm]
}

resource "pveguest_systemd_unit" "networkd_wait_online" {
  for_each   = local.inventory.qemu
  node       = local.host.name
  vmid       = each.value.vmid
  kind       = each.value.kind
  name       = "systemd-networkd-wait-online.service"
  enabled    = false
  active     = false
  masked     = true
  depends_on = [module.vm]
}

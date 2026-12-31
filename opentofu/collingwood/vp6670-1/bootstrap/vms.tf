# This file defines cloud-init network snippets, static guest interfaces, and systemd units that vp6670-infra manages on infrastructure virtual machines.

resource "linux_file" "vm_network" {
  for_each       = local.inventory.qemu
  path           = "${local.vm_snippet_dir}/${each.value.network_snippet}"
  mode           = "0644"
  create_parents = true
  content        = each.value.netplan_yaml
}

resource "pveguest_network_interface" "vm_eth0" {
  for_each    = local.inventory.qemu
  node        = local.host.name
  vmid        = each.value.vmid
  kind        = each.value.kind
  backend     = "netplan"
  optional    = true
  name        = "eth0"
  mac         = each.value.mac
  phase       = "active"
  dhcp4       = false
  slaac       = false
  addresses   = [each.value.cidr]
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
  masked     = false
  depends_on = [pveguest_network_interface.vm_eth0]
}

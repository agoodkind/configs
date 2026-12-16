# This file defines Proxmox SDN zone, virtual network, and subnet resources that suburban/host uses for Suburban guest networking.

resource "proxmox_sdn_applier" "suburban_finalizer" {
  provider  = proxmox.suburban
  on_create = false
}

resource "proxmox_sdn_zone_simple" "suburban" {
  provider = proxmox.suburban
  id       = "suburban"
  nodes    = [module.inventory.host.proxmox_node]
  mtu      = 1500
  ipam     = "pve"

  depends_on = [proxmox_sdn_applier.suburban_finalizer, module.overlay]
}

resource "proxmox_sdn_vnet" "suburban" {
  provider = proxmox.suburban
  id       = module.inventory.host.guest_bridge
  zone     = proxmox_sdn_zone_simple.suburban.id
}

resource "proxmox_sdn_subnet" "suburban_ipv4" {
  provider = proxmox.suburban
  cidr     = module.inventory.host.guest_ipv4_cidr
  gateway  = module.inventory.host.guest_ipv4_gateway
  snat     = false
  vnet     = proxmox_sdn_vnet.suburban.id
}

resource "proxmox_sdn_subnet" "suburban_ipv6" {
  provider = proxmox.suburban
  cidr     = "${module.inventory.host.guest_prefix}/${module.inventory.host.guest_prefix_length}"
  gateway  = module.inventory.host.guest_ipv6_gateway
  snat     = false
  vnet     = proxmox_sdn_vnet.suburban.id
}

resource "proxmox_sdn_applier" "suburban" {
  provider   = proxmox.suburban
  on_destroy = false

  depends_on = [
    proxmox_sdn_subnet.suburban_ipv4,
    proxmox_sdn_subnet.suburban_ipv6,
    proxmox_network_linux_bridge.management,
    terraform_data.uplink_ipv6_activate,
  ]

  lifecycle {
    replace_triggered_by = [
      proxmox_sdn_zone_simple.suburban,
      proxmox_sdn_vnet.suburban,
      proxmox_sdn_subnet.suburban_ipv4,
      proxmox_sdn_subnet.suburban_ipv6,
      terraform_data.uplink_ipv6_activate,
    ]
  }
}

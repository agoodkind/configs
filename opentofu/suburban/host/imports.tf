# This file adopts existing uplink, address translation and DNS settings for Suburban.

import {
  to = pveguest_host_network_bridge.uplink
  id = "${module.inventory.host.pveguest_node_key}:${local.uplink_bridge}"
}

import {
  to = pveguest_host_dhcp.uplink
  id = module.inventory.host.pveguest_node_key
}

import {
  to = pveguest_host_masquerade.guests
  id = module.inventory.host.pveguest_node_key
}

import {
  to = linux_systemd_unit.nftables
  id = local.nftables_unit_name
}

import {
  to = proxmox_virtual_environment_dns.host
  id = module.inventory.host.proxmox_node
}

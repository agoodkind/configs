# This file adopts existing bridge and certificate settings under their new Proxmox node ID.

import {
  to = proxmox_network_linux_bridge.management
  id = "${module.inventory.host.proxmox_node}:${module.inventory.host.management_interface}"
}

import {
  to = proxmox_acme_certificate.host
  id = module.inventory.host.proxmox_node
}

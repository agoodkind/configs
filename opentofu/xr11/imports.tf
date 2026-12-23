# This file lets OpenTofu adopt existing XR11 network roles and grants after a failed state write.

locals {
  ethernet_role = "ScopedEthernet"
  dns_role      = "ScopedDNS"
  node_path     = "/nodes/${local.host.name}"
  ethernet_path = "${local.node_path}/network/${local.host.management_interface}"
}

import {
  to = module.network_access.proxmox_virtual_environment_role.ethernet
  id = local.ethernet_role
}

import {
  to = module.network_access.proxmox_virtual_environment_role.dns
  id = local.dns_role
}

import {
  to = module.network_access.proxmox_acl.ethernet[local.ethernet_path]
  id = "${local.ethernet_path}?${module.contracts.shared_vars.proxmox_api_user}?${local.ethernet_role}"
}

import {
  to = module.network_access.proxmox_acl.dns[local.host.name]
  id = "${local.node_path}?${module.contracts.shared_vars.proxmox_api_user}?${local.dns_role}"
}

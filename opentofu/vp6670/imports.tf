import {
  to = proxmox_storage_directory.local
  id = "local"
}

import {
  to = proxmox_acme_account.host
  id = local.acme_account
}

import {
  to = proxmox_acme_dns_plugin.host
  id = local.acme_plugin
}

import {
  to = proxmox_acme_certificate.host
  id = local.host.name
}

import {
  to = pveguest_host_network_interface.management
  id = local.host.management_interface_id
}

import {
  to = pveguest_host_network_interface.guest_port
  id = local.host.guest_port_id
}

import {
  to = pveguest_host_sriov.guests
  id = local.host.guest_port_id
}

import {
  for_each = local.inventory.lxc
  to       = proxmox_virtual_environment_container.guest[each.key]
  id       = each.value.import_id
}

import {
  for_each = local.inventory.lxc
  to       = pveguest_container_options.hostnic[each.key]
  id       = each.value.import_id
}

import {
  to = proxmox_acme_account.host
  id = local.acme.account
}

import {
  to = proxmox_acme_dns_plugin.host
  id = local.acme.plugin
}

import {
  to = proxmox_acme_certificate.host
  id = local.inventory.host.name
}

import {
  to = proxmox_virtual_environment_dns.host
  id = local.inventory.host.name
}

import {
  for_each = { for id, storage in local.inventory.host.storages : id => storage if storage.type == "dir" }
  to       = proxmox_storage_directory.host[each.key]
  id       = each.key
}

import {
  for_each = { for id, storage in local.inventory.host.storages : id => storage if storage.type == "lvmthin" }
  to       = proxmox_storage_lvmthin.host[each.key]
  id       = each.key
}

import {
  to = pveguest_host_network_interface.management
  id = "${local.inventory.host.name}:${local.inventory.host.management_interface}"
}

import {
  to = pveguest_host_network_interface.guest_port
  id = "${local.inventory.host.name}:${local.inventory.host.guest_port}"
}

import {
  to = pveguest_host_sriov.guest_port
  id = "${local.inventory.host.name}:${local.inventory.host.guest_port}"
}

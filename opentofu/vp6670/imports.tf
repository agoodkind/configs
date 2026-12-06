import {
  to = proxmox_storage_directory.local
  id = "local"
}

import {
  to = proxmox_acme_account.vp6670
  id = local.acme_account
}

import {
  to = proxmox_acme_dns_plugin.vp6670
  id = local.acme_plugin
}

import {
  to = proxmox_acme_certificate.vp6670
  id = module.vp6670.host.name
}

import {
  to = pveguest_host_network_interface.management
  id = "${module.vp6670.host.name}/${module.vp6670.host.management_interface}"
}

import {
  to = pveguest_host_network_interface.guest_port
  id = "${module.vp6670.host.name}/${module.vp6670.host.guest_port}"
}

import {
  to = pveguest_host_sriov.guests
  id = "${module.vp6670.host.name}/${module.vp6670.host.guest_port}"
}

import {
  for_each = module.vp6670.containers
  to       = proxmox_virtual_environment_container.guest[each.key]
  id       = "${module.vp6670.host.name}/${each.value.vmid}"
}

import {
  for_each = module.vp6670.containers
  to       = pveguest_container_options.hostnic[each.key]
  id       = "${module.vp6670.host.name}/${each.value.vmid}"
}

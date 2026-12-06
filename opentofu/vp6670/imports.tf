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
  id = local.vp6670.host.name
}

import {
  to = pveguest_host_network_interface.management
  id = "${local.vp6670.host.name}/${local.vp6670.host.management_interface}"
}

import {
  to = pveguest_host_network_interface.guest_port
  id = "${local.vp6670.host.name}/${local.vp6670.host.guest_port}"
}

import {
  to = pveguest_host_sriov.guests
  id = "${local.vp6670.host.name}/${local.vp6670.host.guest_port}"
}

import {
  for_each = local.containers
  to       = proxmox_virtual_environment_container.guest[each.key]
  id       = "${local.vp6670.host.name}/${each.value.vmid}"
}

import {
  for_each = local.containers
  to       = pveguest_container_options.hostnic[each.key]
  id       = "${local.vp6670.host.name}/${each.value.vmid}"
}

import {
  for_each = { for name, guest in local.containers : name => guest if try(guest.mail_username, null) != null }
  to       = module.base[each.key].pveguest_mail_relay.smtp["smtp2go"]
  id       = "${local.vp6670.host.name}/${each.value.vmid}/${each.value.kind}/${each.value.mail_username}/1"
}

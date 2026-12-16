# This file defines derived Suburban host metadata, guest attributes, and module outputs that OpenTofu workspaces use to configure networking, storage, and services.

locals {
  guest_domain      = "${local.host.guest_network}${local.dot_separator}${local.host.site}${local.dot_separator}${local.host.domain}"
  management_domain = "${local.host.management_network}${local.dot_separator}${local.host.site}${local.dot_separator}${local.host.domain}"
  management_fqdn   = "${local.management_fqdn_prefix}${local.dot_separator}${local.host.name}${local.dot_separator}${local.management_domain}"
  vmid_format       = "${local.vmid_format_prefix}${local.vmid_digit_count}${local.vmid_format_suffix}"

  base_guests = {
    for name, guest in local.guests : name => merge(guest, {
      name          = name
      node          = local.host.proxmox_node
      host_key      = local.host.name
      import_id     = "${local.host.proxmox_node}${local.slash_separator}${guest.vmid}"
      ipv4_address  = cidrhost(local.host.guest_ipv4_cidr, guest.vmid)
      ipv4_cidr     = "${cidrhost(local.host.guest_ipv4_cidr, guest.vmid)}${local.slash_separator}${local.host.guest_ipv4_prefix_length}"
      address       = "${local.host.guest_prefix}${guest.vmid}"
      cidr          = "${local.host.guest_prefix}${guest.vmid}${local.slash_separator}${local.host.guest_prefix_length}"
      gateway       = local.host.guest_ipv6_gateway
      bridge        = local.host.guest_bridge
      datastore_id  = local.host.datastore_id
      hostname      = "${name}${local.dot_separator}${local.guest_domain}"
      mac           = "${local.mac_prefix}${local.colon_separator}${substr(format(local.vmid_format, guest.vmid), local.mac_octet_offset_first, local.mac_octet_digits)}${local.colon_separator}${substr(format(local.vmid_format, guest.vmid), local.mac_octet_offset_second, local.mac_octet_digits)}"
      mail_username = "${local.mail_username_prefix}${replace("${name}${local.dot_separator}${local.guest_domain}", local.dot_separator, local.hyphen_separator)}"
      mail_from     = "${name}${local.mail_from_suffix}${local.at_separator}${local.host.domain}"
    })
  }

  lxc = {
    for name, guest in local.base_guests : name => merge(guest, {
      network_snippet              = local.lxc_network_snippet
      networkd_wait_online_enabled = local.lxc_networkd_wait_online_enabled
    }) if guest.kind == local.lxc_kind
  }

  qemu = {
    for name, guest in local.base_guests : name => merge(guest, {
      network_snippet              = "${name}${local.network_snippet_suffix}"
      networkd_wait_online_enabled = local.qemu_networkd_wait_online_enabled
    }) if guest.kind == local.qemu_kind
  }

  derived      = merge(local.lxc, local.qemu)
  guest_routes = sort([for guest in local.derived : "${guest.address}${local.slash_separator}${local.route_host_prefix_length}"])
}

output "host" {
  value = merge(local.host, {
    guest_domain         = local.guest_domain
    management_domain    = local.management_domain
    management_fqdn      = local.management_fqdn
    api_endpoint         = "${local.https_prefix}${local.ipv6_open_bracket}${local.host.management_ipv6}${local.ipv6_close_bracket}${local.colon_separator}${local.proxmox_api_port}"
    lxc_interface        = local.lxc_interface
    management_ipv4_cidr = "${local.host.management_ipv4}${local.slash_separator}${local.host.management_ipv4_prefix}"
    management_ipv6_cidr = "${local.host.management_ipv6}${local.slash_separator}${local.host.management_ipv6_prefix}"
  })
}

output "guests" {
  value = local.derived
}

output "lxc" {
  value = local.lxc
}

output "qemu" {
  value = local.qemu
}

output "guest_routes" {
  value = local.guest_routes
}

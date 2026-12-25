# This file derives guest network addresses, MAC addresses, VF mappings, and host identity outputs that platform and storage workspaces read.

locals {
  guest_domain      = format(local.guest_formats.domain, local.host.guest_network, local.host.site, local.host.domain)
  management_domain = format(local.guest_formats.domain, local.host.management_network, local.host.site, local.host.domain)
  management_fqdn   = format(local.guest_formats.fqdn, local.host.name, local.management_domain)

  vmid_digits = {
    for name, guest in local.guests : name => format(local.guest_formats.vmid, guest.vmid)
  }
  mac_suffixes = {
    for name, digits in local.vmid_digits : name => format(
      local.guest_formats.mac_suffix,
      substr(digits, local.guest_formats.pair_start, local.guest_formats.pair_len),
      substr(digits, local.guest_formats.pair_next, local.guest_formats.pair_len),
    )
  }
  ipv4_addresses = {
    for name, guest in local.guests : name => cidrhost(local.host.guest_ipv4_cidr, guest.vmid)
  }
  addresses = {
    for name, guest in local.guests : name => format(local.guest_formats.address, local.host.guest_prefix, guest.vmid)
  }
  hostnames = {
    for name, guest in local.guests : name => format(local.guest_formats.hostname, name, local.guest_domain)
  }
  vf_links = {
    for name, guest in local.guests : name => format(local.guest_formats.vf_link, local.vf_link_prefix, guest.vmid)
  }

  derived = {
    for name, guest in local.guests : name => merge(guest, {
      name            = name
      node            = local.host.name
      import_id       = format(local.guest_formats.import_id, local.host.name, guest.vmid)
      ipv4_address    = local.ipv4_addresses[name]
      ipv4_cidr       = format(local.guest_formats.cidr, local.ipv4_addresses[name], local.host.guest_ipv4_prefix_length)
      ipv4_gateway    = local.host.guest_ipv4_gateway
      address         = local.addresses[name]
      cidr            = format(local.guest_formats.cidr, local.addresses[name], local.host.guest_prefix_length)
      hostname        = local.hostnames[name]
      mac             = format(local.guest_formats.mac, local.mac_prefix, local.mac_suffixes[name])
      vf_driver       = lookup(local.vf_drivers, guest.kind, local.guest_null)
      vf_link         = lookup({ (local.guest_kinds.lxc) = local.vf_links[name] }, guest.kind, local.guest_null)
      hostnic         = lookup({ (local.guest_kinds.lxc) = format(local.guest_formats.hostnic, local.vf_links[name], local.lxc_interface) }, guest.kind, local.guest_null)
      network_snippet = lookup({ (local.guest_kinds.qemu) = format(local.guest_formats.network_snippet, name) }, guest.kind, local.guest_null)
      mail_username   = format(local.guest_formats.mail_user, replace(local.hostnames[name], local.guest_formats.dot, local.guest_formats.dash))
      mail_from       = format(local.guest_formats.mail_from, name, local.host.domain)
    })
  }
  lxc  = { for name, guest in local.derived : name => guest if guest.kind == local.guest_kinds.lxc }
  qemu = { for name, guest in local.derived : name => guest if guest.kind == local.guest_kinds.qemu }
}

output "host" {
  value = merge(local.host, {
    vault             = format(local.guest_formats.vault, local.host.name)
    guest_domain      = local.guest_domain
    management_domain = local.management_domain
    management_fqdn   = local.management_fqdn
    api_endpoint      = format(local.guest_formats.api_endpoint, local.management_fqdn, local.proxmox_api_port)
    lxc_interface     = local.lxc_interface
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

output "sriov_vfs" {
  value = { for guest in local.derived : guest.vf => { mac = guest.mac, driver = guest.vf_driver, ifname = guest.vf_link } }
}

output "lxc_links" {
  value = {
    vmids = values(local.lxc)[*].vmid
    links = values(local.lxc)[*].vf_link
  }
}

output "guest_routes" {
  value = sort([for guest in local.derived : format(local.guest_formats.route, guest.address)])
}

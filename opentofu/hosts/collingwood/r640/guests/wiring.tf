# This file derives r640 guest network addresses, MAC addresses, and host identity outputs that platform, storage, and DNS workspaces read.

module "addressing" {
  source = "../../../../modules/addressing/collingwood"
}

locals {
  guest_domain      = format(local.guest_formats.domain, local.host.guest_network, local.host.site, local.host.domain)
  management_domain = format(local.guest_formats.domain, local.host.management_network, local.host.site, local.host.domain)
  management_fqdn   = format(local.guest_formats.fqdn, local.host.name, local.management_domain)
  guest_prefix      = format(local.guest_formats.ipv6_prefix, module.addressing.networks.vmnet.base)
  netplan_routes    = [{ to = local.netplan_default_route, via = local.host.guest_ipv6_gateway }]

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
  addresses = {
    for name, guest in local.guests : name => format(local.guest_formats.address, local.guest_prefix, guest.vmid)
  }
  cidrs = {
    for name, guest in local.guests : name => format(local.guest_formats.cidr, lookup(local.addresses, name, local.guest_null), local.host.guest_prefix_length)
  }
  hostnames = {
    for name, guest in local.guests : name => format(local.guest_formats.hostname, name, local.guest_domain)
  }
  netplan_yamls = {
    for name, guest in local.guests : name => yamlencode({
      version  = local.netplan_version
      renderer = local.netplan_renderer
      ethernets = {
        (local.netplan_interface) = {
          match       = { macaddress = format(local.guest_formats.mac, local.mac_prefix, lookup(local.mac_suffixes, name, local.guest_null)) }
          set-name    = local.netplan_interface
          dhcp4       = local.netplan_dhcp4
          accept-ra   = local.netplan_accept_ra
          addresses   = [lookup(local.cidrs, name, local.guest_null)]
          nameservers = { addresses = local.host.dns_servers }
          routes      = local.netplan_routes
        }
      }
    })
  }

  derived = {
    for name, guest in local.guests : name => merge(guest, {
      name            = name
      node            = local.host.name
      import_id       = format(local.guest_formats.import_id, local.host.name, guest.vmid)
      wait_for_ipv4   = local.wait_for_ipv4
      dns_servers     = local.host.dns_servers
      netplan_yaml    = lookup(local.netplan_yamls, name, local.guest_null)
      address         = lookup(local.addresses, name, local.guest_null)
      cidr            = lookup(local.cidrs, name, local.guest_null)
      ipv6_gateway    = local.host.guest_ipv6_gateway
      hostname        = lookup(local.hostnames, name, local.guest_null)
      mac             = format(local.guest_formats.mac, local.mac_prefix, lookup(local.mac_suffixes, name, local.guest_null))
      vf_driver       = lookup(local.vf_drivers, guest.kind, local.guest_null)
      vf_link         = local.guest_null
      network_snippet = lookup({ (local.guest_kinds.qemu) = format(local.guest_formats.network_snippet, name) }, guest.kind, local.guest_null)
      mail_username   = format(local.guest_formats.mail_user, replace(lookup(local.hostnames, name, local.guest_null), local.guest_formats.dot, local.guest_formats.dash))
      mail_from       = format(local.guest_formats.mail_from, name, local.host.domain)
    })
  }
  lxc  = { for name, guest in local.derived : name => guest if guest.kind == local.guest_kinds.lxc }
  qemu = { for name, guest in local.derived : name => guest if guest.kind == local.guest_kinds.qemu }
}

output "host" {
  value = merge(local.host, {
    guest_prefix      = local.guest_prefix
    vault             = format(local.guest_formats.vault, local.host.site, local.host.name, local.host.instance_index)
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

output "guest_routes" {
  value = sort([for guest in local.derived : format(local.guest_formats.route, guest.address)])
}

# This file defines derived p8z68 host metadata, guest attributes, and module outputs that OpenTofu workspaces use to configure networking, storage, and services.

module "addressing" {
  source = "../../../modules/addressing/suburban"
}

locals {
  global_id          = format(local.global_id_format, local.host.site, local.host.name, local.host.instance_index)
  site_domain        = "${local.host.site}${local.dot_separator}${local.host.domain}"
  guest_domain       = "${local.host.guest_network}${local.dot_separator}${local.site_domain}"
  management_domain  = "${local.host.management_network}${local.dot_separator}${local.site_domain}"
  management_fqdn    = "${local.management_fqdn_prefix}${local.dot_separator}${local.host.name}${local.dot_separator}${local.management_domain}"
  public_pve_fqdn    = format(local.public_pve_fqdn_format, local.global_id, local.public_pve_subdomain, local.host.domain)
  hosts_names        = "${local.management_fqdn}${local.space_separator}${local.host.proxmox_node}"
  vmid_format        = "${local.vmid_format_prefix}${local.vmid_digit_count}${local.vmid_format_suffix}"
  guest_ipv4_cidr    = module.addressing.networks.vmnet.ipv4_cidr
  guest_ipv4_gateway = module.addressing.networks.vmnet.ipv4_gateway
  management_ipv4    = cidrhost(module.addressing.networks.management.ipv4_cidr, local.host.management_ipv4_host)
  management_ipv6    = "${module.addressing.networks.management.base}${local.double_colon_separator}${local.host.management_ipv6_host}"
  guest_prefix       = "${module.addressing.networks.vmnet.base}${local.double_colon_separator}"
  guest_ipv6_gateway = "${local.guest_prefix}${local.host.guest_ipv6_gateway_host}"

  hosts_entries = {
    ipv4 = {
      line  = "${local.management_ipv4}${local.space_separator}${local.hosts_names}"
      match = "${local.hosts_ipv4_match_prefix}${local.host.proxmox_node}${local.hosts_match_suffix}"
    }
    ipv6 = {
      line  = "${local.management_ipv6}${local.space_separator}${local.hosts_names}"
      match = "${local.hosts_ipv6_match_prefix}${local.host.proxmox_node}${local.hosts_match_suffix}"
    }
  }

  sysctls = {
    for key, entry in local.sysctl_entries : key => {
      name  = entry.name
      value = entry.value
      file  = "${local.sysctl_dir_prefix}${local.host.name}${local.hyphen_separator}${entry.filename}${local.sysctl_file_suffix}"
    }
  }

  dns_servers_by_mode = {
    (local.ipv6_only_false_key) = local.host.dns_servers
    (local.ipv6_only_true_key)  = local.host.dns64_servers
  }

  base_guests = {
    for name, guest in local.guests : name => merge(guest, {
      name          = name
      node          = local.host.pveguest_node_key
      host_key      = local.host.name
      import_id     = "${local.host.proxmox_node}${local.slash_separator}${guest.vmid}"
      ipv4_address  = lookup({ (local.ipv6_only_false_key) = cidrhost(local.guest_ipv4_cidr, guest.vmid) }, tostring(guest.ipv6_only), local.guest_null)
      ipv4_cidr     = lookup({ (local.ipv6_only_false_key) = "${cidrhost(local.guest_ipv4_cidr, guest.vmid)}${local.slash_separator}${local.host.guest_ipv4_prefix_length}" }, tostring(guest.ipv6_only), local.guest_null)
      ipv4_gateway  = lookup({ (local.ipv6_only_false_key) = local.guest_ipv4_gateway }, tostring(guest.ipv6_only), local.guest_null)
      wait_for_ipv4 = lookup(local.wait_for_ipv4_by_mode, tostring(guest.ipv6_only), local.default_wait_for_ipv4)
      dns_servers   = lookup(local.dns_servers_by_mode, tostring(guest.ipv6_only), local.host.dns_servers)
      address       = "${local.guest_prefix}${guest.vmid}"
      cidr          = "${local.guest_prefix}${guest.vmid}${local.slash_separator}${local.host.guest_prefix_length}"
      gateway       = local.guest_ipv6_gateway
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
      network_snippet = local.lxc_network_snippet
    }) if guest.kind == local.lxc_kind
  }

  qemu = {
    for name, guest in local.base_guests : name => merge(guest, {
      network_snippet = "${name}${local.network_snippet_suffix}"
    }) if guest.kind == local.qemu_kind
  }

  qemu_ipv6_only = {
    for name, guest in local.qemu : name => guest if guest.ipv6_only
  }

  derived      = merge(local.lxc, local.qemu)
  guest_routes = sort([for guest in local.derived : "${guest.address}${local.slash_separator}${local.route_host_prefix_length}"])
}

output "host" {
  value = merge(local.host, {
    guest_ipv4_cidr      = local.guest_ipv4_cidr
    guest_ipv4_gateway   = local.guest_ipv4_gateway
    management_ipv4      = local.management_ipv4
    guest_prefix         = local.guest_prefix
    guest_ipv6_gateway   = local.guest_ipv6_gateway
    management_ipv6      = local.management_ipv6
    global_id            = local.global_id
    guest_domain         = local.guest_domain
    management_domain    = local.management_domain
    management_fqdn      = local.management_fqdn
    public_pve_fqdn      = local.public_pve_fqdn
    api_endpoint         = "${local.https_prefix}${local.ipv6_open_bracket}${local.management_ipv6}${local.ipv6_close_bracket}${local.colon_separator}${local.proxmox_api_port}"
    lxc_interface        = local.lxc_interface
    management_ipv4_cidr = "${local.management_ipv4}${local.slash_separator}${local.host.management_ipv4_prefix}"
    management_ipv6_cidr = "${local.management_ipv6}${local.slash_separator}${local.host.management_ipv6_prefix}"
    hosts_entries        = local.hosts_entries
    sysctls              = local.sysctls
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

output "qemu_ipv6_only" {
  value = local.qemu_ipv6_only
}

output "guest_routes" {
  value = local.guest_routes
}

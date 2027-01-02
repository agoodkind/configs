# This file derives hypervisor endpoint, network CIDR, hosts entry, and sysctl outputs that r640 and DNS workspaces read.

module "addressing" {
  source = "../../../../modules/addressing/collingwood"
}

locals {
  global_id         = format(local.host_formats.global_id, local.host.site, local.host.name, local.host.instance_index)
  guest_domain      = format(local.host_formats.domain, local.host.guest_network, local.host.site, local.host.domain)
  management_domain = format(local.host_formats.domain, local.host.management_network, local.host.site, local.host.domain)
  management_fqdn   = format(local.host_formats.fqdn, local.host.name, local.management_domain)
  idrac_fqdn        = format(local.host_formats.idrac_fqdn, local.host.name, local.management_domain)
  public_pve_fqdn   = format(local.host_formats.public_pve_fqdn, local.global_id, local.host.domain)
  public_idrac_fqdn = format(local.host_formats.public_idrac_fqdn, local.global_id, local.host.domain)
  management_ipv4   = cidrhost(module.addressing.networks.management.ipv4_cidr, local.host.management_ipv4_host)
  management_ipv6   = format(local.host_formats.ipv6_host, module.addressing.networks.management.base, local.host.management_ipv6_host)
  idrac_ipv6        = format(local.host_formats.ipv6_host, module.addressing.networks.management.base, local.host.idrac_ipv6_host)
  guest_port_sysctls = {
    for port in local.host.guest_ports :
    format(local.host_formats.guest_port_sysctl_key, port) => {
      name  = format(local.host_formats.guest_port_sys, port)
      value = local.host_sysctl_defaults.enabled
      file  = format(local.host_formats.guest_port_cfg, local.host.name, port)
    }
  }
}

output "name" {
  value = local.host.name
}

output "global_id" {
  value = local.global_id
}

output "site" {
  value = local.host.site
}

output "domain" {
  value = local.host.domain
}

output "vault" {
  value = format(local.host_formats.vault, local.host.site, local.host.name, local.host.instance_index)
}

output "guest_domain" {
  value = local.guest_domain
}

output "management_domain" {
  value = local.management_domain
}

output "management_fqdn" {
  value = local.management_fqdn
}

output "idrac_fqdn" {
  value = local.idrac_fqdn
}

output "idrac_ipv6" {
  value = local.idrac_ipv6
}

output "public_pve_fqdn" {
  value = local.public_pve_fqdn
}

output "public_idrac_fqdn" {
  value = local.public_idrac_fqdn
}

output "api_endpoint" {
  value = format(local.host_formats.api_endpoint, local.management_fqdn, local.host_proxmox_api_port)
}

output "lxc_interface" {
  value = local.host_lxc_interface
}

output "management_interface" {
  value = local.host.management_interface
}

output "management_ipv4" {
  value = local.management_ipv4
}

output "management_ipv4_cidr" {
  value = format(local.host_formats.cidr, local.management_ipv4, local.host.management_ipv4_prefix)
}

output "management_ipv4_gateway" {
  value = module.addressing.networks.management.ipv4_gateway
}

output "management_ipv6" {
  value = local.management_ipv6
}

output "management_ipv6_cidr" {
  value = format(local.host_formats.cidr, local.management_ipv6, local.host.management_ipv6_prefix)
}

output "management_interface_id" {
  value = format(local.host_formats.resource_id, local.host.name, local.host.management_interface)
}

output "ssh_host_key" {
  value = local.host.ssh_host_key
}

output "dns_servers" {
  value = local.host.dns_servers
}

output "guest_ports" {
  value = local.host.guest_ports
}

output "guest_port_vfs" {
  value = local.host.guest_port_vfs
}

output "hosts_entries" {
  value = {
    ipv4 = {
      line  = format(local.host_formats.hosts_line, local.management_ipv4, local.management_fqdn, local.host.name)
      match = format(local.host_formats.ipv4_match, local.host.name)
    }
    ipv6 = {
      line  = format(local.host_formats.hosts_line, local.management_ipv6, local.management_fqdn, local.host.name)
      match = format(local.host_formats.ipv6_match, local.host.name)
    }
  }
}

output "sysctls" {
  value = merge(local.guest_port_sysctls, {
    ipv4_forwarding = {
      name  = local.host_sysctl_defaults.ipv4_forwarding
      value = local.host_sysctl_defaults.disabled
      file  = format(local.host_formats.ipv4_fwd_cfg, local.host.name)
    }
    ipv6_forwarding = {
      name  = local.host_sysctl_defaults.ipv6_forwarding
      value = local.host_sysctl_defaults.disabled
      file  = format(local.host_formats.ipv6_fwd_cfg, local.host.name)
    }
  })
}

# This file derives Collingwood IPv4 and IPv6 subnet CIDRs and address bases that host inventories and Cloudflare workspaces consume.

locals {
  ipv4_lan_cidr       = cidrsubnet(local.ipv4_block, local.ipv4_subnet_newbits, local.ipv4_lan_subnet_num)
  ipv4_lan_base       = trimsuffix(local.ipv4_lan_cidr, local.ipv4_cidr_trim_suffix)
  ipv4_lan_gateway    = cidrhost(local.ipv4_lan_cidr, local.ipv4_lan_gateway_host)
  ipv4_beacon_cidr    = cidrsubnet(local.ipv4_block, local.ipv4_subnet_newbits, local.ipv4_beacon_subnet_num)
  ipv4_beacon_address = cidrhost(local.ipv4_beacon_cidr, local.ipv4_beacon_host)
  vmnet_cidr          = cidrsubnet(local.vmnet_block, local.ipv6_host_subnet_newbits, local.ipv6_default_subnet_num)
  management_cidr     = cidrsubnet(local.lan_block, local.ipv6_host_subnet_newbits, local.ipv6_default_subnet_num)
  networks = {
    vmnet = {
      cidr         = local.vmnet_cidr
      base         = trimsuffix(local.vmnet_cidr, local.ipv6_cidr_trim_suffix)
      ipv4_cidr    = local.ipv4_lan_cidr
      ipv4_base    = local.ipv4_lan_base
      ipv4_gateway = local.ipv4_lan_gateway
    }
    management = {
      cidr         = local.management_cidr
      base         = trimsuffix(local.management_cidr, local.ipv6_cidr_trim_suffix)
      ipv4_cidr    = local.ipv4_lan_cidr
      ipv4_base    = local.ipv4_lan_base
      ipv4_gateway = local.ipv4_lan_gateway
    }
    beacon = {
      ipv4_address = local.ipv4_beacon_address
    }
  }
}

output "ipv4_block" {
  value = local.ipv4_block
}

output "vmnet_block" {
  value = local.vmnet_block
}

output "lan_block" {
  value = local.lan_block
}

output "networks" {
  value = local.networks
}

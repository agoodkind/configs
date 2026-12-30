# This file derives Suburban IPv4 and IPv6 subnet CIDRs and address bases that host inventories, Tayga, and Cloudflare workspaces consume.

locals {
  ipv4_management_cidr = cidrsubnet(local.ipv4_block, local.ipv4_subnet_newbits, local.ipv4_management_subnet_num)
  ipv4_vmnet_cidr      = cidrsubnet(local.ipv4_block, local.ipv4_subnet_newbits, local.ipv4_vmnet_subnet_num)
  ipv4_vmnet_gateway   = cidrhost(local.ipv4_vmnet_cidr, local.ipv4_vmnet_gateway_host)
  ipv4_nat64_link_cidr = cidrsubnet(local.ipv4_block, local.ipv4_subnet_newbits, local.ipv4_nat64_link_subnet_num)
  ipv4_nat64_pool_cidr = cidrsubnet(local.ipv4_block, local.ipv4_subnet_newbits, local.ipv4_nat64_pool_subnet_num)
  management_cidr      = cidrsubnet(local.site_block, local.ipv6_host_subnet_newbits, local.ipv6_management_subnet_num)
  vmnet_cidr           = cidrsubnet(local.site_block, local.ipv6_host_subnet_newbits, local.ipv6_vmnet_subnet_num)
  nat64_cidr           = cidrsubnet(local.site_block, local.ipv6_host_subnet_newbits, local.ipv6_nat64_subnet_num)
  networks = {
    management = {
      cidr      = local.management_cidr
      base      = trimsuffix(local.management_cidr, local.ipv6_cidr_trim_suffix)
      ipv4_cidr = local.ipv4_management_cidr
      ipv4_base = trimsuffix(local.ipv4_management_cidr, local.ipv4_cidr_trim_suffix)
    }
    vmnet = {
      cidr         = local.vmnet_cidr
      base         = trimsuffix(local.vmnet_cidr, local.ipv6_cidr_trim_suffix)
      ipv4_cidr    = local.ipv4_vmnet_cidr
      ipv4_base    = trimsuffix(local.ipv4_vmnet_cidr, local.ipv4_cidr_trim_suffix)
      ipv4_gateway = local.ipv4_vmnet_gateway
    }
    nat64 = {
      cidr           = local.nat64_cidr
      base           = trimsuffix(local.nat64_cidr, local.ipv6_cidr_trim_suffix)
      ipv4_link_cidr = local.ipv4_nat64_link_cidr
      ipv4_pool_cidr = local.ipv4_nat64_pool_cidr
    }
  }
}

output "ipv4_block" {
  value = local.ipv4_block
}

output "site_block" {
  value = local.site_block
}

output "networks" {
  value = local.networks
}

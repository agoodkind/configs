# This file defines Suburban IPv4 and IPv6 prefix blocks and subnet parameters that Suburban addressing wiring derives for hosts and edge workspaces.

locals {
  ipv4_block                 = "10.240.0.0/16"
  ipv4_subnet_newbits        = 8
  ipv4_management_subnet_num = 0
  ipv4_vmnet_subnet_num      = 1
  ipv4_vmnet_gateway_host    = 254
  ipv4_nat64_link_subnet_num = 64
  ipv4_nat64_pool_subnet_num = 65
  ipv4_cidr_trim_suffix      = ".0/24"
  site_block                 = "3d06:bad:b01:200::/56"
  ipv6_host_subnet_newbits   = 8
  ipv6_management_subnet_num = 0
  ipv6_vmnet_subnet_num      = 1
  ipv6_nat64_subnet_num      = 100
  ipv6_cidr_trim_suffix      = "::/64"
}

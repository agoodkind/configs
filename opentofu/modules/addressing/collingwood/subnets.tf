# This file defines Collingwood IPv4 and IPv6 prefix blocks and subnet parameters that Collingwood addressing wiring derives for hosts and edge workspaces.

locals {
  ipv4_block               = "10.230.0.0/16"
  ipv4_subnet_newbits      = 8
  ipv4_lan_subnet_num      = 0
  ipv4_lan_gateway_host    = 1
  ipv4_beacon_subnet_num   = 255
  ipv4_beacon_host         = 254
  ipv4_cidr_trim_suffix    = ".0/24"
  vmnet_block              = "3d06:bad:b01::/56"
  lan_block                = "3d06:bad:b01:300::/56"
  ipv6_host_subnet_newbits = 8
  ipv6_default_subnet_num  = 0
  ipv6_cidr_trim_suffix    = "::/64"
}

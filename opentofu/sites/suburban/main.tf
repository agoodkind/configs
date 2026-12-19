# This file defines Suburban site domain and internal network prefixes shared across OpenTofu workspaces.

variable "root_domain" {
  type = string
}

locals {
  name        = "suburban"
  domain      = "${local.name}.${var.root_domain}"
  ipv4_prefix = "10.240.0.0/16"
  ipv6_prefix = "3d06:bad:b01:200::/56"
  networks = {
    management = {
      domain = "management.${local.domain}"
      ipv4   = "10.240.0.0/24"
      ipv6   = "3d06:bad:b01:200::/64"
    }
    vmnet = {
      domain = "vmnet.${local.domain}"
      ipv4   = "10.240.1.0/24"
      ipv6   = "3d06:bad:b01:201::/64"
    }
  }
}

output "name" { value = local.name }
output "domain" { value = local.domain }
output "ipv4_prefix" { value = local.ipv4_prefix }
output "ipv6_prefix" { value = local.ipv6_prefix }
output "networks" { value = local.networks }

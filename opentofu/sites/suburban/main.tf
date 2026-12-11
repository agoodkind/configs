terraform {
  required_version = ">= 1.11"
}

variable "root_domain" {
  type = string
}

locals {
  name   = "suburban"
  domain = "${local.name}.${var.root_domain}"
  networks = {
    lan = {
      domain = "lan.${local.domain}"
      ipv4   = "10.240.0.0/24"
      ipv6   = "3d06:bad:b01:200::/56"
    }
  }
}

output "name" { value = local.name }
output "domain" { value = local.domain }
output "networks" { value = local.networks }

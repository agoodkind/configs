# This file defines Suburban site domain and internal network prefixes shared across OpenTofu workspaces.

variable "root_domain" {
  type = string
}

locals {
  name   = "suburban"
  domain = "${local.name}.${var.root_domain}"
  networks = {
    management = {
      domain = "management.${local.domain}"
    }
    vmnet = {
      domain = "vmnet.${local.domain}"
    }
  }
}

output "name" { value = local.name }
output "domain" { value = local.domain }
output "networks" { value = local.networks }

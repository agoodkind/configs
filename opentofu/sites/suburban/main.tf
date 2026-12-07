variable "root_domain" {
  type = string
}

locals {
  name   = "suburban"
  domain = "${local.name}.${var.root_domain}"
  networks = {
    lan = "lan.${local.domain}"
  }
}

output "name" { value = local.name }
output "domain" { value = local.domain }
output "networks" { value = local.networks }

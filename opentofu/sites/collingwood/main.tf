terraform {
  required_version = ">= 1.11"
}

variable "root_domain" {
  type = string
}

locals {
  name   = "collingwood"
  domain = "${local.name}.${var.root_domain}"
  # TODO: separate prefixes once mwan gets deployed on xr11 bf2
  networks = {
    management = {
      domain = "management.${local.domain}"
      ipv4   = "10.230.0.0/24"
      ipv6   = "3d06:bad:b01:300::/64"
    }
    vmnet = {
      domain = "vmnet.${local.domain}"
      ipv4   = "10.230.0.0/24"
      ipv6   = "3d06:bad:b01:300::/64"
    }
  }
}

output "name" { value = local.name }
output "domain" { value = local.domain }
output "networks" { value = local.networks }

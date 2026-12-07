variable "root_domain" {
  type = string
}

locals {
  name        = "collingwood"
  domain      = "${local.name}.${var.root_domain}"
  shared_ipv4 = "10.230.0.0/24"
  shared_ipv6 = "3d06:bad:b01:300::/64"
  networks = {
    management = {
      domain = "management.${local.domain}"
      ipv4   = local.shared_ipv4
      ipv6   = local.shared_ipv6
    }
    vmnet = {
      domain = "vmnet.${local.domain}"
      ipv4   = local.shared_ipv4
      ipv6   = local.shared_ipv6
    }
    general = {
      domain = "general.${local.domain}"
    }
    privileged = {
      domain = "privileged.${local.domain}"
    }
  }
}

output "name" { value = local.name }
output "domain" { value = local.domain }
output "networks" { value = local.networks }

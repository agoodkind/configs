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
    }
    vmnet = {
      domain = "vmnet.${local.domain}"
    }
  }
}

output "name" { value = local.name }
output "domain" { value = local.domain }
output "networks" { value = local.networks }

variable "root_domain" {
  type = string
}

locals {
  name   = "collingwood"
  domain = "${local.name}.${var.root_domain}"
  networks = {
    management = "management.${local.domain}"
    vmnet      = "vmnet.${local.domain}"
    general    = "general.${local.domain}"
    privileged = "privileged.${local.domain}"
  }
}

output "name" { value = local.name }
output "domain" { value = local.domain }
output "networks" { value = local.networks }

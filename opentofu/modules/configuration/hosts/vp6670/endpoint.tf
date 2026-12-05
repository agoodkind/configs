# Derive deployment lock address from host identity.

module "identity" { source = "../../services/vp6670_hypervisor" }

locals {
  lock_endpoint = {
    address = module.identity.value.fqdn
    user    = local.settings.lock_endpoint.user
  }
}

output "identity" { value = module.identity.value }
output "lock_endpoint" { value = local.lock_endpoint }

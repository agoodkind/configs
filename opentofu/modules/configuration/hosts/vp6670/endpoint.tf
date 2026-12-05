module "identity" { source = "../../services/vp6670_hypervisor" }
output "identity" { value = module.identity.value }
output "lock_endpoint" { value = { user = "root", address = module.identity.value.fqdn } }

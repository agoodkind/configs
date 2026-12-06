module "identity" { source = "../../services/suburban_hypervisor" }
output "lock_endpoint" { value = { user = "root", address = module.identity.value.ipv6 } }
output "proxmox_endpoint" { value = "https://[${module.identity.value.ipv6}]:8006/" }

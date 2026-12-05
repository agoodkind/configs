# VP6670 assigns network interfaces and addresses to each Proxmox guest.

output "guest_networks" { value = local.settings.guest_networks }
output "guest_pf" { value = local.settings.sriov.primary }
output "guest_pf_secondary" { value = local.settings.sriov.secondary }

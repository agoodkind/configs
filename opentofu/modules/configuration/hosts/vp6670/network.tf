# Export VP6670 network assignments for guest and VF provisioning.

output "guest_networks" { value = local.settings.guest_networks }
output "guest_pf" { value = local.settings.sriov.primary }
output "guest_pf_secondary" { value = local.settings.sriov.secondary }

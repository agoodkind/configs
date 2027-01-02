# This file exports critical PCI hardware mapping resources that protected workspaces inspect for maintenance gating.

output "maintenance_critical_resources" {
  description = "Runtime-critical PCI mapping resource owned by modules/proxmox/vf-mapping."
  value       = true

  depends_on = [
    proxmox_hardware_mapping_pci.vf,
  ]
}

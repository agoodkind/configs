# Export host artifacts for its assigned VMs.

output "cloud_image_id" { value = proxmox_download_file.image.id }
output "pci_mappings" {
  value = {
    for key, id in local.primary_mapping_ids : key => proxmox_hardware_mapping_pci.guest[id].name
  }
}

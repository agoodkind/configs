# Export host artifacts for its assigned VMs.

output "cloud_image_id" { value = proxmox_download_file.image.id }
output "pci_mappings" { value = { for key, mapping in proxmox_hardware_mapping_pci.guest : key => mapping.name } }

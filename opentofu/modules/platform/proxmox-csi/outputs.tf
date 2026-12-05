output "storage_class_name" {
  description = "StorageClass for claims that retain their backing Proxmox disks."
  value       = var.storage_class_name
}

output "release_name" {
  description = "Installed Proxmox CSI Helm release name."
  value       = helm_release.driver.name
}

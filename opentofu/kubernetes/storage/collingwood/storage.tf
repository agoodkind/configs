# This file defines systemd disk mount units that kubernetes/storage/collingwood installs on r640 storage servers for SSD metadata and HDD bulk volumes.

locals {
  storage_units = toset([
    "k3s-storage-filesystem.service",
    "var-lib-rancher-k3s-storage.mount",
    "k3s-cold-filesystem.service",
    "var-lib-rancher-k3s-cold.mount",
    "k3s.service.d/storage.conf",
  ])
  storage_unit_key_format  = "%s/%s"
  storage_unit_path_format = "/etc/systemd/system/%s"
  storage_unit_file_format = "%s/files/%s"
}

resource "pveguest_file" "storage_unit" {
  for_each = local.storage_unit_files
  node     = each.value.node
  vmid     = each.value.vmid
  kind     = each.value.kind
  path     = each.value.path
  content  = file(each.value.source_file)
}

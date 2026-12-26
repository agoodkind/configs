# This file defines storage units that kubernetes/infra/collingwood installs on infra-k3s-2 to mount persistent volumes on a separate disk.

locals {
  storage_units = toset([
    "k3s-storage-filesystem.service",
    "var-lib-rancher-k3s-storage.mount",
    "k3s-agent.service.d/storage.conf",
  ])
  storage_unit_path_format = "/etc/systemd/system/%s"
  storage_unit_file_format = "%s/files/%s"
}

resource "pveguest_file" "storage_unit" {
  for_each = local.storage_units
  node     = local.worker_guest.node
  vmid     = local.worker_guest.vmid
  kind     = local.worker_guest.kind
  path     = format(local.storage_unit_path_format, each.key)
  content  = file(format(local.storage_unit_file_format, path.module, each.value))
}

# This file combines published patches and derives per-port paths for Proxmox access rules.

locals {
  patch_content = join(local.patch_separator, [
    for source in local.patch_sources : data.http.patch[source].response_body
  ])
  ethernet_paths = toset(flatten([
    for node, interfaces in var.ethernet_interfaces : [
      for name in interfaces : format(local.ethernet_path, node, name)
    ]
  ]))
}

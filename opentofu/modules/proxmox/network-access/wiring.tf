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

  token_ethernet_acls = merge([
    for token_id in var.automation_tokens : {
      for path in local.ethernet_paths :
      format(local.token_acl_key_format, token_id, path) => {
        token_id = token_id
        path     = path
      }
    }
  ]...)

  dns_nodes = toset(compact([var.dns_node]))

  token_dns_acls = merge([
    for token_id in var.automation_tokens : {
      for node in local.dns_nodes :
      format(local.token_acl_key_format, token_id, node) => {
        token_id = token_id
        path     = format(local.dns_path_format, node)
      }
    }
  ]...)
}

# This file selects Proxmox patches and scoped privileges for each host.

locals {
  network_nodes = compact([var.host_network_node])
  network_roles = {
    for node in local.network_nodes : local.host_network_role => {
      path       = local.host_network_path
      privileges = local.host_network_privileges
    }
  }
  roles = merge(local.base_roles, local.network_roles)

  user_role_acls = merge([
    for user_id in compact([var.automation_user]) : {
      for role_id, role in local.roles :
      role_id => {
        user_id = user_id
        path    = role.path
      }
    }
  ]...)

  token_role_acls = merge([
    for token_id in var.automation_tokens : {
      for role_id, role in local.roles :
      format(local.token_acl_key_format, token_id, role_id) => {
        token_id = token_id
        role_id  = role_id
        path     = role.path
      }
    }
  ]...)

  patch_sources = {
    for target, sources in local.base_patch_sources : target => concat(sources, [
      for node in local.network_nodes : local.host_network_patches[target]
      if contains(keys(local.host_network_patches), target)
    ])
  }
  overlay_files = setunion(toset([local.script_source]), toset(flatten(values(local.patch_sources))), local.template_sources)
  patch_contents = {
    for target, sources in local.patch_sources :
    target => join(local.patch_separator, [for source in sources : data.http.files[source].response_body])
  }
  overlay_hashes = concat(
    [for file in linux_file.patches : sha256(file.content)],
    [sha256(linux_file.script.content)],
    [for file in linux_file.templates : sha256(file.content)],
  )
}

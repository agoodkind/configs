# This file defines consumer manifest discovery settings and a temporary empty pveguest resource while seaweedfs/collingwood drops retired LXC resources from state.

locals {
  access_root_relative = "../.."
  access_manifest_glob = "*/**/seaweedfs-collingwood.yaml"
  path_join_format     = "%s/%s"
  identities_key       = "identities"
  empty_list           = []
  lookup_default       = null
  retired_lxc_files    = tomap({})
}

resource "pveguest_file" "retired_lxc" {
  for_each = local.retired_lxc_files

  node    = each.value.node
  vmid    = each.value.vmid
  kind    = each.value.kind
  path    = each.value.path
  content = each.value.content
  mode    = each.value.mode
}

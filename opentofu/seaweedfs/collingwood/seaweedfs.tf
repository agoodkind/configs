# This file defines consumer manifest discovery settings for seaweedfs/collingwood.

locals {
  access_root_relative = "../.."
  access_manifest_glob = "*/**/seaweedfs-collingwood.yaml"
  path_join_format     = "%s/%s"
  identities_key       = "identities"
  empty_list           = []
  lookup_default       = null
}

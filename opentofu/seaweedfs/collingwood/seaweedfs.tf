# This file defines site name, S3 configuration versions, and consumer manifest discovery settings for seaweedfs/collingwood.

locals {
  vp6670_s3_config_version = 4
  r640_s3_config_version   = 1
  r640_guest_name          = "seaweedfs-r640"
  access_root_relative     = "../.."
  access_manifest_glob     = "*/**/seaweedfs-collingwood.yaml"
  path_join_format         = "%s/%s"
  identities_key           = "identities"
  empty_list               = []
  lookup_default           = null
}

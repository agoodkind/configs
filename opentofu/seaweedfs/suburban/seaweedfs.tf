# This file defines site name, S3 configuration version, consumer manifest discovery settings, and systemd state directory drop-in for seaweedfs/suburban.

locals {
  s3_config_version    = 1
  seaweedfs_guest_name = "seaweedfs-qa"
  access_root_relative = "../.."
  access_manifest_glob = "*/**/seaweedfs-suburban.yaml"
  state_directory_path = "/etc/systemd/system/seaweedfs.service.d/storage.conf"
  state_directory_mode = "0644"
  state_directory_file = "files/storage.conf"
  path_join_format     = "%s/%s"
  identities_key       = "identities"
  empty_list           = []
  lookup_default       = null
}

resource "pveguest_file" "state_directory" {
  node    = local.seaweedfs.node
  vmid    = local.seaweedfs.vmid
  kind    = local.seaweedfs.kind
  path    = local.state_directory_path
  mode    = local.state_directory_mode
  content = local.state_directory_content
}

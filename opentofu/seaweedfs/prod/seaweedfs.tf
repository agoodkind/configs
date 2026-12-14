# This file defines SeaweedFS binary, S3 configuration, and systemd service resources that seaweedfs/prod manages on vp6670.

resource "pveguest_download" "weed" {
  node           = local.seaweedfs.node
  vmid           = local.seaweedfs.vmid
  kind           = local.seaweedfs.kind
  path           = "/usr/local/bin/weed"
  url            = "https://github.com/seaweedfs/seaweedfs/releases/download/4.56/linux_amd64.tar.gz"
  sha256         = "a8e88eddf8d3d11bcc1ed9da13f005a62f30d2c960d0f33e1ad1c34642223a77"
  archive_member = "weed"
  mode           = "0755"
}

resource "pveguest_file" "s3_config" {
  node = local.seaweedfs.node
  vmid = local.seaweedfs.vmid
  kind = local.seaweedfs.kind
  path = "/etc/seaweedfs/s3.json"
  mode = "0600"
  content_wo = templatefile("${path.module}/files/s3.json.tftpl", {
    access_key                = ephemeral.onepassword_item.s3_access_key.password
    secret_key                = ephemeral.onepassword_item.s3_secret_key.password
    tack_tidb_prod_access_key = ephemeral.onepassword_item.tack_tidb_prod_s3_access_key.password
    tack_tidb_prod_secret_key = ephemeral.onepassword_item.tack_tidb_prod_s3_secret_key.password
    tack_tidb_qa_access_key   = ephemeral.onepassword_item.tack_tidb_qa_s3_access_key.password
    tack_tidb_qa_secret_key   = ephemeral.onepassword_item.tack_tidb_qa_s3_secret_key.password
  })
  content_wo_version = 3
}

resource "pveguest_file" "unit" {
  node    = local.seaweedfs.node
  vmid    = local.seaweedfs.vmid
  kind    = local.seaweedfs.kind
  path    = "/etc/systemd/system/seaweedfs.service"
  content = file("${path.module}/files/seaweedfs.service")
}

resource "pveguest_systemd_unit" "seaweedfs" {
  node    = local.seaweedfs.node
  vmid    = local.seaweedfs.vmid
  kind    = local.seaweedfs.kind
  name    = "seaweedfs.service"
  enabled = true
  active  = true
  restart_on = {
    binary = pveguest_download.weed.file_sha256
    unit   = pveguest_file.unit.sha256
    s3     = tostring(pveguest_file.s3_config.content_wo_version)
  }
}

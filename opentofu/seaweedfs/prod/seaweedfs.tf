resource "pveguest_download" "weed" {
  node           = module.vp6670.guests.seaweedfs.node
  vmid           = module.vp6670.guests.seaweedfs.vmid
  kind           = module.vp6670.guests.seaweedfs.kind
  path           = "/usr/local/bin/weed"
  url            = "https://github.com/seaweedfs/seaweedfs/releases/download/4.56/linux_amd64.tar.gz"
  sha256         = "a8e88eddf8d3d11bcc1ed9da13f005a62f30d2c960d0f33e1ad1c34642223a77"
  archive_member = "weed"
  mode           = "0755"
}

resource "pveguest_file" "s3_config" {
  node = module.vp6670.guests.seaweedfs.node
  vmid = module.vp6670.guests.seaweedfs.vmid
  kind = module.vp6670.guests.seaweedfs.kind
  path = "/etc/seaweedfs/s3.json"
  mode = "0600"
  content_wo = templatefile("${path.module}/files/s3.json.tftpl", {
    access_key = ephemeral.onepassword_item.s3_access_key.password
    secret_key = ephemeral.onepassword_item.s3_secret_key.password
  })
  content_wo_version = 1
}

resource "pveguest_file" "unit" {
  node    = module.vp6670.guests.seaweedfs.node
  vmid    = module.vp6670.guests.seaweedfs.vmid
  kind    = module.vp6670.guests.seaweedfs.kind
  path    = "/etc/systemd/system/seaweedfs.service"
  content = file("${path.module}/files/seaweedfs.service")
}

resource "pveguest_systemd_unit" "seaweedfs" {
  node    = module.vp6670.guests.seaweedfs.node
  vmid    = module.vp6670.guests.seaweedfs.vmid
  kind    = module.vp6670.guests.seaweedfs.kind
  name    = "seaweedfs.service"
  enabled = true
  active  = true
  restart_on = {
    binary = pveguest_download.weed.file_sha256
    unit   = pveguest_file.unit.sha256
    s3     = tostring(pveguest_file.s3_config.content_wo_version)
  }
}

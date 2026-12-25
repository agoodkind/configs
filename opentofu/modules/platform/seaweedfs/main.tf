# This file defines SeaweedFS binary, S3 configuration, and systemd service resources that SeaweedFS workspaces apply to a Proxmox guest.

resource "pveguest_download" "weed" {
  node           = var.guest.node
  vmid           = var.guest.vmid
  kind           = var.guest.kind
  path           = "/usr/local/bin/weed"
  url            = "https://github.com/seaweedfs/seaweedfs/releases/download/4.56/linux_amd64.tar.gz"
  sha256         = "a8e88eddf8d3d11bcc1ed9da13f005a62f30d2c960d0f33e1ad1c34642223a77"
  archive_member = "weed"
  mode           = "0755"
}

resource "pveguest_file" "s3_config" {
  node = var.guest.node
  vmid = var.guest.vmid
  kind = var.guest.kind
  path = "/etc/seaweedfs/s3.json"
  mode = "0600"
  content_wo = jsonencode({
    identities = [
      for identity in var.identities : {
        name = identity.name
        credentials = [
          {
            accessKey = identity.access_key
            secretKey = identity.secret_key
          }
        ]
        actions = identity.actions
      }
    ]
  })
  content_wo_version = var.s3_config_version
}

resource "pveguest_file" "unit" {
  node = var.guest.node
  vmid = var.guest.vmid
  kind = var.guest.kind
  path = "/etc/systemd/system/seaweedfs.service"
  content = templatefile("${path.module}/files/seaweedfs.service.tftpl", {
    address = var.guest.address
  })
}

resource "pveguest_systemd_unit" "seaweedfs" {
  node    = var.guest.node
  vmid    = var.guest.vmid
  kind    = var.guest.kind
  name    = "seaweedfs.service"
  enabled = true
  active  = true
  restart_on = {
    binary = pveguest_download.weed.file_sha256
    unit   = pveguest_file.unit.sha256
    s3     = tostring(pveguest_file.s3_config.content_wo_version)
  }
}

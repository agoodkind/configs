# This file defines Debian cloud image download that suburban/host uses to provision Suburban QA virtual machines.

resource "proxmox_download_file" "debian" {
  provider           = proxmox.suburban
  node_name          = module.inventory.host.proxmox_node
  datastore_id       = module.inventory.host.image_datastore
  content_type       = "import"
  file_name          = local.debian_cloud_image_file_name
  url                = local.debian_cloud_image_url
  checksum           = local.debian_cloud_image_sha512
  checksum_algorithm = "sha512"

  depends_on = [proxmox_storage_directory.local]
}

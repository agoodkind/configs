# This file defines a Debian image and additional disks that p8z68 uses to provision virtual machines.

locals {
  vm_data_disks = [
    {
      vmid         = 227
      interface    = "scsi1"
      datastore_id = "slow-zfs"
      size_gib     = 48
      serial       = "vm227-runtime"
      backup       = false
      replicate    = false
    },
    {
      vmid         = 228
      interface    = "scsi1"
      datastore_id = "local-zfs"
      size_gib     = 80
      serial       = "vm228-storage"
      backup       = false
      replicate    = false
    },
  ]
}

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

locals {
  optional_interfaces = {
    storage-qa-k3s-1 = true
  }
  default_optional = null
}

resource "pveguest_network_interface" "vm_eth0" {
  for_each    = module.inventory.qemu_ipv6_only
  node        = each.value.node
  vmid        = each.value.vmid
  kind        = each.value.kind
  backend     = "netplan"
  optional    = lookup(local.optional_interfaces, each.key, local.default_optional)
  name        = "eth0"
  mac         = each.value.mac
  phase       = "active"
  dhcp4       = false
  slaac       = false
  gateway6    = each.value.gateway
  addresses   = [each.value.cidr]
  dns_servers = each.value.dns_servers

  depends_on = [module.vm, module.base]
}

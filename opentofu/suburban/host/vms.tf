# This file defines Proxmox cloud-init virtual machines that suburban/host provisions on Suburban hypervisor for QA K3s nodes.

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

module "vm" {
  source   = "../../modules/platform/cloud-vm"
  for_each = local.managed_qemu

  providers = {
    proxmox = proxmox.suburban
  }

  guest = {
    node              = each.value.node
    node_name         = module.inventory.host.proxmox_node
    vmid              = each.value.vmid
    hostname          = each.value.hostname
    service_key       = each.value.name
    bridge            = each.value.bridge
    mac_address       = each.value.mac
    ipv4_cidr         = local.guest_ipv4_cidrs[each.key]
    ipv4_gateway      = module.inventory.host.guest_ipv4_gateway
    ipv6_cidr         = each.value.cidr
    ipv6_gateway      = each.value.gateway
    dns_servers       = module.inventory.host.dns_servers
    datastore_id      = each.value.datastore_id
    image_datastore   = module.inventory.host.image_datastore
    snippet_datastore = module.inventory.host.snippet_datastore
  }

  cloud_image           = null
  shared_cloud_image_id = proxmox_download_file.debian.id
  network_data_file_id  = null
  pci_mapping           = null
  tags                  = [each.value.kind]

  vm_capacity = {
    cores      = each.value.cores
    memory_mib = each.value.memory_mib
    disk_gib   = each.value.disk_gib
  }

  initialization = {
    public_keys     = []
    packages        = local.vm_packages
    filename_prefix = each.value.name
  }

  depends_on = [proxmox_sdn_applier.suburban]
}

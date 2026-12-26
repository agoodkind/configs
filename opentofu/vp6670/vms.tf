# This file defines cloud images, network snippets, and virtual machines that vp6670 provisions for cluster guests.

locals {
  empty_data_disks = {}
  vm_data_disks = [
    {
      vmid         = 124
      interface    = "scsi1"
      datastore_id = "local-lvm"
      size_gib     = 100
      serial       = "vm124-storage"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 127
      interface    = "scsi1"
      datastore_id = "local-lvm"
      size_gib     = 100
      serial       = "vm127-storage"
      backup       = true
      replicate    = false
    },
    {
      vmid         = 128
      interface    = "scsi1"
      datastore_id = "local-lvm"
      size_gib     = 100
      serial       = "vm128-storage"
      backup       = true
      replicate    = false
    },
  ]
}

resource "proxmox_download_file" "debian" {
  node_name          = local.host.name
  datastore_id       = "local"
  content_type       = "import"
  file_name          = "debian-13-generic-amd64-20261103-2651.qcow2"
  url                = "https://cloud.debian.org/images/cloud/trixie/20261103-2651/debian-13-generic-amd64-20261103-2651.qcow2"
  checksum           = "1207e6e3efaff8ee77ab7a32c156a3eea6a9e53f94cfc48efbd1f49ba554ca36ac62ab27395aa813a1775a8c0a393b1a1ce5377d9e5670f6113e3110c57fee4b"
  checksum_algorithm = "sha512"
}

resource "proxmox_virtual_environment_file" "vm_network" {
  for_each     = local.inventory.qemu
  node_name    = local.host.name
  datastore_id = "local"
  content_type = "snippets"

  source_raw {
    file_name = each.value.network_snippet
    data = yamlencode({
      version  = 2
      renderer = "networkd"
      ethernets = {
        eth0 = {
          match       = { macaddress = each.value.mac }
          set-name    = "eth0"
          dhcp4       = false
          accept-ra   = true
          addresses   = [each.value.ipv4_cidr, each.value.cidr]
          routes      = [{ to = "default", via = each.value.ipv4_gateway }]
          nameservers = { addresses = local.host.dns_servers }
        }
      }
    })
  }
}

module "vm" {
  source   = "../modules/platform/cloud-vm"
  for_each = local.inventory.qemu

  guest = {
    node              = local.host.name
    node_name         = local.host.name
    vmid              = each.value.vmid
    hostname          = each.value.hostname
    service_key       = each.value.name
    mac_address       = each.value.mac
    dns_servers       = local.host.dns_servers
    datastore_id      = "local-lvm"
    image_datastore   = "local"
    snippet_datastore = "local"
  }
  cloud_image           = null
  shared_cloud_image_id = proxmox_download_file.debian.id
  network_data_file_id  = proxmox_virtual_environment_file.vm_network[each.key].id
  pci_mapping           = module.vf_mapping[each.key].name
  tags                  = [each.value.kind]
  vm_capacity = {
    cores      = each.value.cores
    memory_mib = each.value.memory_mib
    disk_gib   = each.value.disk_gib
    data_disks = lookup(local.vm_data_disks_by_vmid, each.value.vmid, local.empty_data_disks)
  }
  initialization = {
    public_keys     = []
    packages        = ["qemu-guest-agent", "curl", "iptables", "conntrack"]
    filename_prefix = each.value.name
  }
}

resource "pveguest_network_interface" "vm_eth0" {
  for_each    = local.inventory.qemu
  node        = local.host.name
  vmid        = each.value.vmid
  kind        = each.value.kind
  backend     = "netplan"
  name        = "eth0"
  mac         = each.value.mac
  phase       = "active"
  dhcp4       = false
  slaac       = true
  addresses   = [each.value.ipv4_cidr, each.value.cidr]
  gateway4    = each.value.ipv4_gateway
  dns_servers = local.host.dns_servers
  depends_on  = [module.vm]
}

resource "pveguest_systemd_unit" "networkd_wait_online" {
  for_each = local.inventory.qemu
  node     = local.host.name
  vmid     = module.vm[each.key].vmid
  kind     = each.value.kind
  name     = "systemd-networkd-wait-online.service"
  enabled  = false
  active   = false
  masked   = true
}

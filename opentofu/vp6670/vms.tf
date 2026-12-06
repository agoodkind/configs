resource "proxmox_download_file" "debian" {
  node_name          = local.vp6670.host.name
  datastore_id       = "local"
  content_type       = "import"
  file_name          = "debian-13-generic-amd64-20261103-2651.qcow2"
  url                = "https://cloud.debian.org/images/cloud/trixie/20261103-2651/debian-13-generic-amd64-20261103-2651.qcow2"
  checksum           = "1207e6e3efaff8ee77ab7a32c156a3eea6a9e53f94cfc48efbd1f49ba554ca36ac62ab27395aa813a1775a8c0a393b1a1ce5377d9e5670f6113e3110c57fee4b"
  checksum_algorithm = "sha512"
}

data "pveguest_host_sriov" "guests" {
  node       = local.vp6670.host.name
  ifname     = local.vp6670.host.guest_port
  depends_on = [pveguest_host_sriov.guests]
}

data "proxmox_hardware_pci" "vfs" {
  node_name           = local.vp6670.host.name
  pci_class_blacklist = []
  depends_on          = [pveguest_host_sriov.guests]
}

locals {
  vm_pci_devices = { for name, guest in local.vms : name => one([
    for device in data.proxmox_hardware_pci.vfs.devices : device
    if device.id == data.pveguest_host_sriov.guests.actual_vfs[tostring(guest.vf)].pci
  ]) }
}

resource "proxmox_hardware_mapping_pci" "vm" {
  for_each = local.vm_pci_devices
  name     = each.key

  map = [{
    node         = local.vp6670.host.name
    path         = each.value.id
    id           = "${trimprefix(each.value.vendor, "0x")}:${trimprefix(each.value.device, "0x")}"
    subsystem_id = "${trimprefix(each.value.subsystem_vendor, "0x")}:${trimprefix(each.value.subsystem_device, "0x")}"
    iommu_group  = each.value.iommu_group
  }]
}

resource "proxmox_virtual_environment_file" "vm_network" {
  for_each     = local.vms
  node_name    = local.vp6670.host.name
  datastore_id = "local"
  content_type = "snippets"

  source_raw {
    file_name = "${each.key}-network.yaml"
    data = yamlencode({
      version  = 2
      renderer = "networkd"
      ethernets = {
        eth0 = {
          match       = { macaddress = each.value.mac }
          set-name    = "eth0"
          dhcp4       = true
          accept-ra   = true
          addresses   = ["${each.value.address}/${local.vp6670.host.guest_prefix_length}"]
          nameservers = { addresses = local.vp6670.host.dns_servers }
        }
      }
    })
  }
}

module "vm" {
  source   = "../modules/platform/cloud-vm"
  for_each = local.vms

  guest = {
    node              = local.vp6670.host.name
    node_name         = local.vp6670.host.name
    vmid              = each.value.vmid
    hostname          = "${each.key}.vmnet.${local.vp6670.host.site}.goodkind.io"
    service_key       = each.key
    mac_address       = each.value.mac
    dns_servers       = local.vp6670.host.dns_servers
    datastore_id      = "local-lvm"
    image_datastore   = "local"
    snippet_datastore = "local"
  }
  cloud_image           = null
  shared_cloud_image_id = proxmox_download_file.debian.id
  network_data_file_id  = proxmox_virtual_environment_file.vm_network[each.key].id
  pci_mapping           = proxmox_hardware_mapping_pci.vm[each.key].name
  tags                  = [each.value.kind, each.value.group]
  vm_capacity = {
    cores      = each.value.cores
    memory_mib = each.value.memory_mib
    disk_gib   = each.value.disk_gib
  }
  initialization = {
    public_keys     = []
    packages        = ["qemu-guest-agent", "curl", "iptables", "conntrack"]
    filename_prefix = each.key
  }
}

resource "pveguest_systemd_unit" "networkd_wait_online" {
  for_each = local.vms
  node     = local.vp6670.host.name
  vmid     = module.vm[each.key].vmid
  kind     = each.value.kind
  name     = "systemd-networkd-wait-online.service"
  enabled  = false
  active   = false
  masked   = true
}

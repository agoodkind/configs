# Download a shared VM image and map host network devices for K3s servers.

terraform {
  required_providers {
    proxmox  = { source = "bpg/proxmox", version = ">= 0.125.1" }
    pveguest = { source = "tofu.home.arpa/agoodkind/pveguest", version = ">= 0.1.10" }
  }
}

resource "proxmox_download_file" "image" {
  node_name          = var.host.node_name
  datastore_id       = var.host.image_datastore
  content_type       = "import"
  file_name          = var.cloud_image.file_name
  url                = var.cloud_image.url
  checksum           = var.cloud_image.sha512
  checksum_algorithm = "sha512"
}

data "pveguest_host_sriov" "interface" {
  count  = var.sriov_interface == null ? 0 : 1
  node   = var.host.key
  ifname = var.sriov_interface
}

data "proxmox_hardware_pci" "host" {
  count               = var.sriov_interface == null ? 0 : 1
  node_name           = var.host.node_name
  pci_class_blacklist = []
}

locals {
  primary_mapping_ids = {
    for key, guest in var.guests : key => "vm${guest.vmid}-primary"
    if var.sriov_interface != null
  }
  pci_addresses = {
    for key, id in local.primary_mapping_ids : id => data.pveguest_host_sriov.interface[0].actual_vfs[tostring(var.guests[key].vf_index)].pci
  }
  pci_devices = { for key, address in local.pci_addresses : key =>
    one([for device in data.proxmox_hardware_pci.host[0].devices : device if device.id == address])
  }
}

resource "proxmox_hardware_mapping_pci" "guest" {
  for_each = local.pci_devices
  name     = each.key

  lifecycle {
    precondition {
      condition     = length(distinct(values(local.pci_addresses))) == length(local.pci_addresses)
      error_message = "Assign distinct PCI devices to every VM network interface on ${var.host.key}."
    }
  }

  map = [{
    node         = var.host.node_name
    path         = each.value.id
    id           = "${trimprefix(each.value.vendor, "0x")}:${trimprefix(each.value.device, "0x")}"
    subsystem_id = "${trimprefix(each.value.subsystem_vendor, "0x")}:${trimprefix(each.value.subsystem_device, "0x")}"
    iommu_group  = each.value.iommu_group
  }]
}

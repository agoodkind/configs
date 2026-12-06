terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox = { source = "bpg/proxmox", version = ">= 0.116.0" }
  }
}

variable "node" {
  description = "Proxmox node that has the VF."
  type        = string
}

variable "name" {
  description = "Name of the PCI mapping."
  type        = string
}

variable "vf" {
  description = "VF number on the guest port."
  type        = number
}

variable "vfs" {
  description = "PCI address of each VF on the guest port, keyed by VF number."
  type        = map(object({ pci = string }))
}

locals {
  pci = var.vfs[tostring(var.vf)].pci
}

data "proxmox_hardware_pci" "vf" {
  node_name           = var.node
  pci_class_blacklist = []
  filters             = { id = local.pci }
}

locals {
  device = one(data.proxmox_hardware_pci.vf.devices)
}

resource "proxmox_hardware_mapping_pci" "vf" {
  name = var.name

  map = [{
    node         = var.node
    path         = local.device.id
    id           = "${trimprefix(local.device.vendor, "0x")}:${trimprefix(local.device.device, "0x")}"
    subsystem_id = "${trimprefix(local.device.subsystem_vendor, "0x")}:${trimprefix(local.device.subsystem_device, "0x")}"
    iommu_group  = local.device.iommu_group
  }]
}

output "name" {
  value = proxmox_hardware_mapping_pci.vf.name
}

# This file defines a Proxmox PCI hardware mapping module that host workspaces use to pass SR-IOV virtual functions to virtual machines.

terraform {
  required_version = ">= 1.11"
  required_providers {
    proxmox = { source = "bpg/proxmox", version = ">= 0.116.0" }
  }
}

variable "node" {
  description = "Proxmox node name."
  type        = string
}

variable "name" {
  description = "PCI mapping name."
  type        = string
}

variable "pci" {
  description = "PCI domain, bus, slot, and function address of virtual function."
  type        = string
}

data "proxmox_hardware_pci" "vf" {
  node_name           = var.node
  pci_class_blacklist = []
  filters             = { id = var.pci }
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

data "pveguest_host_sriov" "guests" {
  node   = module.configuration.placement.node.key
  ifname = module.configuration.placement.guest_pf
}

data "pveguest_host_sriov" "guests_secondary" {
  node   = module.configuration.placement.node.key
  ifname = module.configuration.placement.guest_pf_secondary
}

data "proxmox_hardware_pci" "tack" {
  node_name           = module.configuration.placement.node.name
  pci_class_blacklist = []
}

locals {
  tack_vf = module.configuration.placement.guest_networks.tack_k3s
  vm_networks = { for key in setunion(["tack_k3s"], keys(module.configuration.k3s_workers)) :
    key => module.configuration.placement.guest_networks[key]
  }
  pci_interfaces = merge([
    for key, network in local.vm_networks : {
      (key) = {
        name    = "vm${network.vmid}-primary"
        address = data.pveguest_host_sriov.guests.actual_vfs[tostring(network.index)].pci
      }
      ("${key}-secondary") = {
        name    = "vm${network.vmid}-secondary"
        address = data.pveguest_host_sriov.guests_secondary.actual_vfs[tostring(network.index)].pci
      }
    }
  ]...)
  pci_mappings = { for interface in values(local.pci_interfaces) : interface.name => {
    name   = interface.name
    device = one([for device in data.proxmox_hardware_pci.tack.devices : device if device.id == interface.address])
  } }
}

resource "proxmox_hardware_mapping_pci" "guest" {
  for_each = local.pci_mappings
  name     = each.value.name

  lifecycle {
    precondition {
      condition = try(each.value.device.iommu_group >= 0 && length([
        for device in data.proxmox_hardware_pci.tack.devices : device.id
        if device.iommu_group == each.value.device.iommu_group
      ]) == 1, false)
      error_message = "Assign ${each.key} a VF with its own IOMMU group."
    }
    precondition {
      condition     = length(distinct([for interface in values(local.pci_interfaces) : interface.address])) == length(local.pci_interfaces)
      error_message = "Assign distinct PCI devices to every VM network interface."
    }
  }

  map = [{
    node         = module.configuration.placement.node.name
    path         = each.value.device.id
    id           = "${trimprefix(each.value.device.vendor, "0x")}:${trimprefix(each.value.device.device, "0x")}"
    subsystem_id = "${trimprefix(each.value.device.subsystem_vendor, "0x")}:${trimprefix(each.value.device.subsystem_device, "0x")}"
    iommu_group  = each.value.device.iommu_group
  }]
}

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
  retained_guests = merge(module.configuration.k3s_servers, module.configuration.k3s_workers)
  pci_addresses = merge(
    {
      for guest in values(module.configuration.k3s_workers) :
      "vm${guest.vmid}-primary" => data.pveguest_host_sriov.guests.actual_vfs[tostring(guest.vf_index)].pci
    },
    {
      for guest in values(local.retained_guests) :
      "vm${guest.vmid}-secondary" => data.pveguest_host_sriov.guests_secondary.actual_vfs[tostring(guest.vf_index)].pci
      if try(guest.network.secondary_mac, null) != null
    },
  )
  pci_devices = { for key, address in local.pci_addresses : key =>
    one([for device in data.proxmox_hardware_pci.tack.devices : device if device.id == address])
  }
}

resource "proxmox_hardware_mapping_pci" "guest" {
  for_each = local.pci_devices
  name     = each.key

  lifecycle {
    precondition {
      condition = try(each.value.iommu_group >= 0 && length([
        for device in data.proxmox_hardware_pci.tack.devices : device.id
        if device.iommu_group == each.value.iommu_group
      ]) == 1, false)
      error_message = "Assign ${each.key} a VF with its own IOMMU group."
    }
    precondition {
      condition     = length(distinct(values(local.pci_addresses))) == length(local.pci_addresses)
      error_message = "Assign distinct PCI devices to every VM network interface."
    }
  }

  map = [{
    node         = module.configuration.placement.node.name
    path         = each.value.id
    id           = "${trimprefix(each.value.vendor, "0x")}:${trimprefix(each.value.device, "0x")}"
    subsystem_id = "${trimprefix(each.value.subsystem_vendor, "0x")}:${trimprefix(each.value.subsystem_device, "0x")}"
    iommu_group  = each.value.iommu_group
  }]
}
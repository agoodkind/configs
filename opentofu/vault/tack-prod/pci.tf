data "pveguest_host_sriov" "guests" {
  node   = module.vault_network.node.key
  ifname = module.vault_network.guest_pf
}

data "pveguest_host_sriov" "guests_secondary" {
  node   = module.vault_network.node.key
  ifname = module.vault_network.guest_pf_secondary
}

data "proxmox_hardware_pci" "tack" {
  node_name           = module.vault_network.node.name
  pci_class_blacklist = []
}

locals {
  tack_vf = module.vault_network.guest_networks.tack_k3s
  vm_networks = { for key in setunion(["tack_k3s"], keys(module.configuration.k3s_workers)) :
    key => module.vault_network.guest_networks[key]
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
  pci_devices = { for key, interface in local.pci_interfaces : key => {
    name   = interface.name
    device = one([for device in data.proxmox_hardware_pci.tack.devices : device if device.id == interface.address])
  } }
  # Retain old mapping IDs until both VMs use new IDs.
  pci_mappings = merge(
    { for key, mapping in local.pci_devices : key => {
      name   = "vault-${replace(key, "_", "-")}"
      device = mapping.device
    } },
    { for mapping in values(local.pci_devices) : mapping.name => mapping },
  )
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
    node         = module.vault_network.node.name
    path         = each.value.device.id
    id           = "${trimprefix(each.value.device.vendor, "0x")}:${trimprefix(each.value.device.device, "0x")}"
    subsystem_id = "${trimprefix(each.value.device.subsystem_vendor, "0x")}:${trimprefix(each.value.device.subsystem_device, "0x")}"
    iommu_group  = each.value.device.iommu_group
  }]
}

moved {
  from = proxmox_hardware_mapping_pci.tack
  to   = proxmox_hardware_mapping_pci.guest["tack_k3s"]
}

moved {
  from = proxmox_hardware_mapping_pci.tack_secondary
  to   = proxmox_hardware_mapping_pci.guest["tack_k3s-secondary"]
}

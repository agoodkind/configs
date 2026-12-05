# Attach a dedicated virtual network interface and private dashboard address to Terrakube.

data "pveguest_host_sriov" "guest" {
  node   = local.guest.node
  ifname = module.configuration.vf.interface
}

locals {
  vf = data.pveguest_host_sriov.guest.actual_vfs[tostring(module.configuration.vf.index)]
}

data "proxmox_hardware_pci" "host" {
  node_name           = local.guest.node_name
  pci_class_blacklist = []
}

locals {
  pci_device = one([for device in data.proxmox_hardware_pci.host.devices : device if device.id == local.vf.pci])
}

resource "proxmox_hardware_mapping_pci" "terrakube" {
  name = "terrakube-prod"

  map = [{
    node         = local.guest.node_name
    path         = local.pci_device.id
    id           = "${trimprefix(local.pci_device.vendor, "0x")}:${trimprefix(local.pci_device.device, "0x")}"
    subsystem_id = "${trimprefix(local.pci_device.subsystem_vendor, "0x")}:${trimprefix(local.pci_device.subsystem_device, "0x")}"
    iommu_group  = local.pci_device.iommu_group
  }]

  lifecycle {
    precondition {
      condition     = local.pci_device.iommu_group >= 0 && length([for device in data.proxmox_hardware_pci.host.devices : device if device.iommu_group == local.pci_device.iommu_group]) == 1
      error_message = "Assign Terrakube a network function in its own IOMMU group."
    }
  }
}

resource "proxmox_virtual_environment_file" "network" {
  node_name    = local.guest.node_name
  datastore_id = local.guest.snippet_datastore
  content_type = "snippets"

  source_raw {
    file_name = "terrakube-${local.guest.vmid}-network.yaml"
    data = templatefile("${path.module}/files/network.yaml.tftpl", {
      addresses = [local.guest.ipv6_cidr, "${local.dashboard.ipv6}/128"]
      dns       = local.guest.dns_servers
    })
  }
}

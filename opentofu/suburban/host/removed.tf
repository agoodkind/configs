# This file detaches obsolete network resources and old node identifiers from suburban/host state after manual host cleanup.

removed {
  from = remote_file.uplink_ipv6

  lifecycle {
    destroy = false
  }
}

removed {
  from = terraform_data.uplink_ipv6_activate

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.suburban.proxmox_network_linux_bridge.trunk_suburban

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.suburban.proxmox_network_linux_vlan.trunk_vlan_100_suburban

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.suburban.proxmox_network_linux_bridge.vm_management_suburban

  lifecycle {
    destroy = false
  }
}

removed {
  from = proxmox_acme_certificate.suburban

  lifecycle {
    destroy = false
  }
}

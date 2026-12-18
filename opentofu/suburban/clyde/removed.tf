# This file detaches Clyde container and base configuration from suburban/clyde state while verifying that container 224 remains live on Suburban.

data "proxmox_virtual_environment_container" "clyde" {
  provider  = proxmox.suburban
  node_name = module.inventory.host.proxmox_node
  vm_id     = module.inventory.lxc.clyde.vmid
}

output "detached_clyde_vmid" {
  value = data.proxmox_virtual_environment_container.clyde.vm_id
}

removed {
  from = module.suburban

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base

  lifecycle {
    destroy = false
  }
}

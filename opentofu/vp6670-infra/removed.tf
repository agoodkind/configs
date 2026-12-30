# This file drops legacy Proxmox snippet file resources from vp6670-infra state without deleting live files while linux_file assumes ownership.

removed {
  from = proxmox_virtual_environment_file.vm_network

  lifecycle {
    destroy = false
  }
}

removed {
  from = module.vm.proxmox_virtual_environment_file.cloud_init

  lifecycle {
    destroy = false
  }
}

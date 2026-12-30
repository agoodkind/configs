# This file drops legacy Proxmox cloud-init snippet resources from p8z68 state without deleting live files while linux_file assumes ownership.

removed {
  from = module.vm.proxmox_virtual_environment_file.cloud_init

  lifecycle {
    destroy = false
  }
}

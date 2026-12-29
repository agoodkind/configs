# This file drops legacy Proxmox pool membership resources from proxmox/access/r640 state without detaching live virtual machines while cloud-vm assumes pool ownership.

removed {
  from = module.access.proxmox_pool_membership.vm

  lifecycle {
    destroy = false
  }
}

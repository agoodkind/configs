# This file drops retired LXC SeaweedFS module resources from seaweedfs/collingwood state ahead of Proxmox container deletion.

removed {
  from = module.seaweedfs

  lifecycle {
    destroy = false
  }
}

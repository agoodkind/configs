# This file drops retired LXC SeaweedFS resources from seaweedfs/suburban state ahead of Proxmox container deletion.

removed {
  from = module.seaweedfs

  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_file.state_directory

  lifecycle {
    destroy = false
  }
}

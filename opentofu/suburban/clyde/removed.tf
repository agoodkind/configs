# This file detaches Clyde container and base configuration from suburban/clyde state without destroying live Proxmox resources during adoption into suburban/host.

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

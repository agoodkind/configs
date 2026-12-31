# OpenTofu releases VM and guest state without deleting running machines.

removed {
  from = module.vm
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

removed {
  from = pveguest_network_interface.vm_eth0
  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_systemd_unit.networkd_wait_online
  lifecycle {
    destroy = false
  }
}

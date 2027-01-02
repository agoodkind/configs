# OpenTofu retires wait service entries after Netplan takes control of VM startup.

removed {
  from = pveguest_systemd_unit.networkd_wait_online

  lifecycle {
    destroy = false
  }
}

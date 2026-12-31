# OpenTofu forgets VM wait service entries without changing guest services.

removed {
  from = pveguest_systemd_unit.retired_base_wait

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

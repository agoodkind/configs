# OpenTofu groups VM wait service entries for removal while containers keep their existing settings.

moved {
  from = module.base["tack-k3s-4"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["tack-k3s-4"]
}

moved {
  from = module.base["tack-k3s-5"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["tack-k3s-5"]
}

moved {
  from = module.base["tack-k3s-6"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["tack-k3s-6"]
}

moved {
  from = module.base["storage-k3s-1"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["storage-k3s-1"]
}

moved {
  from = module.base["storage-k3s-2"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["storage-k3s-2"]
}

moved {
  from = module.base["monitoring-k3s-1"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["monitoring-k3s-1"]
}

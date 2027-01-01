# OpenTofu groups VM wait service entries for removal while containers keep their existing settings.

moved {
  from = module.base["storage-qa-k3s-1"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["storage-qa-k3s-1"]
}

moved {
  from = module.base["tack-qa-k3s-1"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["tack-qa-k3s-1"]
}

moved {
  from = module.base["tack-qa-k3s-2"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["tack-qa-k3s-2"]
}

moved {
  from = module.base["tack-qa-k3s-3"].pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.retired_base_wait["tack-qa-k3s-3"]
}

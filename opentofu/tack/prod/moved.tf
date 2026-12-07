moved {
  from = module.k3s.module.runtime
  to   = module.k3s.module.runtime["tack-k3s-1"]
}

moved {
  from = module.k3s.pveguest_file.configuration
  to   = module.k3s.pveguest_file.configuration["tack-k3s-1"]
}

moved {
  from = module.k3s.pveguest_file.server_token
  to   = module.k3s.pveguest_file.server_token["tack-k3s-1"]
}

moved {
  from = module.k3s.pveguest_file.snapshot_credentials[0]
  to   = module.k3s.pveguest_file.snapshot_credentials["tack-k3s-1"]
}

moved {
  from = module.k3s.pveguest_file.service
  to   = module.k3s.pveguest_file.service["tack-k3s-1"]
}

moved {
  from = module.k3s.pveguest_systemd_unit.server
  to   = module.k3s.pveguest_systemd_unit.server["tack-k3s-1"]
}

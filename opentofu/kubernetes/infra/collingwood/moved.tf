# This file defines one-time state moves that kubernetes/infra/collingwood uses to rename control-plane server state from onepassword-connect to infra-k3s-1.

moved {
  from = module.k3s.module.runtime["onepassword-connect"]
  to   = module.k3s.module.runtime["infra-k3s-1"]
}

moved {
  from = module.k3s.pveguest_file.configuration["onepassword-connect"]
  to   = module.k3s.pveguest_file.configuration["infra-k3s-1"]
}

moved {
  from = module.k3s.pveguest_file.server_token["onepassword-connect"]
  to   = module.k3s.pveguest_file.server_token["infra-k3s-1"]
}

moved {
  from = module.k3s.pveguest_file.service["onepassword-connect"]
  to   = module.k3s.pveguest_file.service["infra-k3s-1"]
}

moved {
  from = module.k3s.pveguest_systemd_unit.server["onepassword-connect"]
  to   = module.k3s.pveguest_systemd_unit.server["infra-k3s-1"]
}

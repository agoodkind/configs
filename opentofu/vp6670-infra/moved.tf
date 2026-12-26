# This file defines one-time state moves that vp6670-infra uses to rename virtual machine 129 from onepassword-connect to infra-k3s-1 without recreating it.

moved {
  from = pveguest_host_sriov_vf.guest["onepassword-connect"]
  to   = pveguest_host_sriov_vf.guest["infra-k3s-1"]
}

moved {
  from = module.vm["onepassword-connect"]
  to   = module.vm["infra-k3s-1"]
}

moved {
  from = pveguest_network_interface.vm_eth0["onepassword-connect"]
  to   = pveguest_network_interface.vm_eth0["infra-k3s-1"]
}

moved {
  from = pveguest_systemd_unit.networkd_wait_online["onepassword-connect"]
  to   = pveguest_systemd_unit.networkd_wait_online["infra-k3s-1"]
}

moved {
  from = module.base["onepassword-connect"]
  to   = module.base["infra-k3s-1"]
}

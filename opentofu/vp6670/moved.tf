# This file defines one-time state moves that vp6670 pairs with removed.tf to detach infrastructure virtual machines 129 and 130 from for_each maps without destroying them.

moved {
  from = pveguest_host_sriov_vf.guest["onepassword-connect"]
  to   = pveguest_host_sriov_vf.detached_onepassword_connect
}

moved {
  from = pveguest_host_sriov_vf.guest["infra-k3s-2"]
  to   = pveguest_host_sriov_vf.detached_infra_k3s_2
}

moved {
  from = module.vf_mapping["onepassword-connect"]
  to   = module.detached_vf_mapping_onepassword_connect
}

moved {
  from = module.vf_mapping["infra-k3s-2"]
  to   = module.detached_vf_mapping_infra_k3s_2
}

moved {
  from = proxmox_virtual_environment_file.vm_network["onepassword-connect"]
  to   = proxmox_virtual_environment_file.detached_vm_network_onepassword_connect
}

moved {
  from = proxmox_virtual_environment_file.vm_network["infra-k3s-2"]
  to   = proxmox_virtual_environment_file.detached_vm_network_infra_k3s_2
}

moved {
  from = module.vm["onepassword-connect"]
  to   = module.detached_vm_onepassword_connect
}

moved {
  from = module.vm["infra-k3s-2"]
  to   = module.detached_vm_infra_k3s_2
}

moved {
  from = pveguest_network_interface.vm_eth0["onepassword-connect"]
  to   = pveguest_network_interface.detached_vm_eth0_onepassword_connect
}

moved {
  from = pveguest_network_interface.vm_eth0["infra-k3s-2"]
  to   = pveguest_network_interface.detached_vm_eth0_infra_k3s_2
}

moved {
  from = pveguest_systemd_unit.networkd_wait_online["onepassword-connect"]
  to   = pveguest_systemd_unit.detached_wait_online_onepassword_connect
}

moved {
  from = pveguest_systemd_unit.networkd_wait_online["infra-k3s-2"]
  to   = pveguest_systemd_unit.detached_wait_online_infra_k3s_2
}

moved {
  from = module.base["onepassword-connect"]
  to   = module.detached_base_onepassword_connect
}

moved {
  from = module.base["infra-k3s-2"]
  to   = module.detached_base_infra_k3s_2
}

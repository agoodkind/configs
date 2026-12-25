# This file defines one-time state removals that vp6670 uses to release infrastructure virtual machines 129 and 130 to vp6670-infra without destroying them.

removed {
  from = pveguest_host_sriov_vf.detached_onepassword_connect
  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_host_sriov_vf.detached_infra_k3s_2
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.detached_vf_mapping_onepassword_connect
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.detached_vf_mapping_infra_k3s_2
  lifecycle {
    destroy = false
  }
}

removed {
  from = proxmox_virtual_environment_file.detached_vm_network_onepassword_connect
  lifecycle {
    destroy = false
  }
}

removed {
  from = proxmox_virtual_environment_file.detached_vm_network_infra_k3s_2
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.detached_vm_onepassword_connect
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.detached_vm_infra_k3s_2
  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_network_interface.detached_vm_eth0_onepassword_connect
  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_network_interface.detached_vm_eth0_infra_k3s_2
  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_systemd_unit.detached_wait_online_onepassword_connect
  lifecycle {
    destroy = false
  }
}

removed {
  from = pveguest_systemd_unit.detached_wait_online_infra_k3s_2
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.detached_base_onepassword_connect
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.detached_base_infra_k3s_2
  lifecycle {
    destroy = false
  }
}

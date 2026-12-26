# This file defines one-time state imports that vp6670-infra uses to adopt existing infrastructure virtual machines from vp6670 without recreating them.

import {
  to = pveguest_host_sriov_vf.guest["onepassword-connect"]
  id = "vp6670/enp2s0f0np0/11"
}

import {
  to = pveguest_host_sriov_vf.guest["infra-k3s-2"]
  id = "vp6670/enp2s0f0np0/12"
}

import {
  to = module.vf_mapping["onepassword-connect"].proxmox_hardware_mapping_pci.vf
  id = "onepassword-connect"
}

import {
  to = module.vf_mapping["infra-k3s-2"].proxmox_hardware_mapping_pci.vf
  id = "infra-k3s-2"
}

import {
  to = module.vm["onepassword-connect"].proxmox_virtual_environment_vm.server
  id = "vp6670/129"
}

import {
  to = module.vm["infra-k3s-2"].proxmox_virtual_environment_vm.server
  id = "vp6670/130"
}

import {
  to = pveguest_systemd_unit.networkd_wait_online["onepassword-connect"]
  id = "vp6670/129/qemu/systemd-networkd-wait-online.service"
}

import {
  to = pveguest_systemd_unit.networkd_wait_online["infra-k3s-2"]
  id = "vp6670/130/qemu/systemd-networkd-wait-online.service"
}

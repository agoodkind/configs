# Retain production Tack resource identities during Kubernetes configuration changes.

moved {
  from = module.tack_k3s.proxmox_download_file.cloud_image
  to   = module.tack_k3s_vm.proxmox_download_file.cloud_image
}

moved {
  from = module.tack_k3s.proxmox_virtual_environment_file.cloud_init
  to   = module.tack_k3s_vm.proxmox_virtual_environment_file.cloud_init
}

moved {
  from = module.tack_k3s.proxmox_virtual_environment_vm.server
  to   = module.tack_k3s_vm.proxmox_virtual_environment_vm.server
}

moved {
  from = module.tack_k3s.module.base
  to   = module.tack_k3s_base
}

moved {
  from = module.tack_k3s_base.pveguest_systemd_unit.networkd_wait_online[0]
  to   = pveguest_systemd_unit.networkd_wait_online
}

moved {
  from = module.tack_k3s.pveguest_file.application_manifest
  to   = module.tack_application.pveguest_file.application_manifest
}

moved {
  from = module.tack_k3s.pveguest_file.ledger_ca
  to   = module.tack_application.pveguest_file.ledger_ca
}

moved {
  from = module.tack_k3s.pveguest_file.application_tmpfiles
  to   = module.tack_application.pveguest_file.application_tmpfiles
}

moved {
  from = module.tack_k3s.pveguest_file.application_files_service
  to   = module.tack_application.pveguest_file.application_files_service
}

moved {
  from = module.tack_k3s.pveguest_file.application_files_order
  to   = module.tack_application.pveguest_file.application_files_order
}

moved {
  from = module.tack_k3s.pveguest_file.application_secret
  to   = module.tack_application.pveguest_file.application_secret
}

moved {
  from = module.tack_k3s.pveguest_systemd_unit.application_files
  to   = module.tack_application.pveguest_systemd_unit.application_files
}

moved {
  from = module.tack_k3s_vm
  to   = module.k3s_vp6670.module.tack_server["tack_k3s_server_1"].module.vm
}

moved {
  from = module.tack_k3s_vm.proxmox_download_file.cloud_image[0]
  to   = module.k3s_vp6670.module.k3s_host["vp6670"].proxmox_download_file.image
}

moved {
  from = module.tack_k3s_base
  to   = module.k3s_vp6670.module.tack_server["tack_k3s_server_1"].module.base
}

moved {
  from = pveguest_systemd_unit.networkd_wait_online
  to   = module.k3s_vp6670.module.tack_server["tack_k3s_server_1"].pveguest_systemd_unit.networkd_wait_online
}

moved {
  from = module.tack_k3s
  to   = module.k3s_vp6670.module.tack_server["tack_k3s_server_1"].module.server
}

moved {
  from = proxmox_hardware_mapping_pci.guest["vm124-primary"]
  to   = module.k3s_vp6670.module.k3s_host["vp6670"].proxmox_hardware_mapping_pci.guest["vm124-primary"]
}

moved {
  from = module.k3s_worker_vm["tack_k3s_worker_1"]
  to   = module.k3s_vp6670.module.tack_server["tack_k3s_server_2"].module.vm
}

moved {
  from = module.k3s_worker_base["tack_k3s_worker_1"]
  to   = module.k3s_vp6670.module.tack_server["tack_k3s_server_2"].module.base
}

moved {
  from = module.k3s_agent["tack_k3s_worker_1"].module.runtime
  to   = module.k3s_vp6670.module.tack_server["tack_k3s_server_2"].module.server.module.runtime
}

moved {
  from = module.k3s_agent["tack_k3s_worker_1"].pveguest_file.configuration
  to   = module.k3s_vp6670.module.tack_server["tack_k3s_server_2"].module.server.pveguest_file.configuration
}

moved {
  from = proxmox_hardware_mapping_pci.guest["vm127-primary"]
  to   = module.k3s_vp6670.module.k3s_host["vp6670"].proxmox_hardware_mapping_pci.guest["vm127-primary"]
}

moved {
  from = module.tack_application
  to   = module.tack_application["tack_k3s_server_1"]
}

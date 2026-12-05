# Preserve resource identities while extracting shared K3s modules.

locals {
  retained_pci_mapping_names = {
    tack_k3s_2 = "vault-tack-k3s-worker-1"
  }
}

moved {
  from = module.tack_k3s_vm.proxmox_download_file.cloud_image[0]
  to   = proxmox_download_file.k3s_image
}
moved {
  from = proxmox_download_file.k3s_image
  to   = module.k3s_vault.module.k3s_host["vault"].proxmox_download_file.image
}
moved {
  from = proxmox_hardware_mapping_pci.tack
  to   = proxmox_hardware_mapping_pci.guest["tack_k3s"]
}
moved {
  from = proxmox_hardware_mapping_pci.guest["tack_k3s_worker_1"]
  to   = proxmox_hardware_mapping_pci.guest["tack_k3s_2"]
}
moved {
  from = proxmox_hardware_mapping_pci.guest
  to   = module.k3s_vault.module.k3s_host["vault"].proxmox_hardware_mapping_pci.guest
}
moved {
  from = module.tack_server["tack_k3s"].module.application
  to   = module.tack_application["tack_k3s"]
}
moved {
  from = module.tack_server["tack_k3s_2"].module.application
  to   = module.tack_application["tack_k3s_2"]
}
moved {
  from = module.tack_server["tack_k3s_3"].module.application
  to   = module.tack_application["tack_k3s_3"]
}

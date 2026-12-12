# This file wires Proxmox overlay patches, SR-IOV roles, and container hostnic roles that vp6670 uses to grant automation privileges.

locals {
  hostnic_retained_roles = [
    "PVEAdmin",
    "SysModify",
    "PVEVMAdmin",
    "ScopedAcmeCertificate",
    "ScopedContainerFeatures",
    "ScopedGuestExec",
    "ScopedVsock",
  ]
}

module "overlay" {
  source = "../modules/overlay"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host        = local.host.management_fqdn
  remote_host     = local.host.management_fqdn
  ssh_private_key = data.onepassword_item.deployment_ssh_key.private_key_openssh
  commit          = "c6427c4f65394859840db51ce3a05fbbf8f9dd82"
  automation_user = module.contracts.shared_vars.proxmox_api_user
  acme_account    = local.acme_account
  acme_plugin     = local.acme_plugin
}

module "overlay_sriov" {
  source = "../modules/overlay/sriov"

  providers = {
    proxmox = proxmox.access
  }

  automation_user = module.contracts.shared_vars.proxmox_api_user

  depends_on = [module.overlay]
}

module "overlay_hostnic" {
  source = "../modules/overlay/hostnic"

  providers = {
    proxmox = proxmox.access
  }

  automation_user = module.contracts.shared_vars.proxmox_api_user
  vmids           = local.inventory.lxc_links.vmids
  links           = local.inventory.lxc_links.links
  retained_roles  = local.hostnic_retained_roles

  depends_on = [module.overlay]
}

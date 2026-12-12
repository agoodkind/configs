# This file wires overlay modules that vp6670 uses to install Proxmox patches and grant automation roles.

module "overlay" {
  source = "../modules/overlay"

  providers = {
    proxmox = proxmox.access
  }

  ssh_host        = local.host.management_fqdn
  remote_host     = local.host.management_fqdn
  ssh_private_key = data.onepassword_item.deployment_ssh_key.private_key_openssh
  commit          = local.overlay_commit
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

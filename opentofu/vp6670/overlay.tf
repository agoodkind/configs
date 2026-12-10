module "overlay" {
  source = "../modules/overlay"

  ssh_host        = local.host.management_fqdn
  ssh_private_key = data.onepassword_item.deployment_ssh_key.private_key_openssh
  node_name       = local.host.name
  commit          = "c6427c4f65394859840db51ce3a05fbbf8f9dd82"
  guest_api       = true
  automation_user = module.contracts.shared_vars.proxmox_api_user
  sriov           = true
  acme_account    = local.acme_account
  acme_plugin     = local.acme_plugin

  container_options = {
    retained_roles = ["PVEAdmin", "SysModify", "PVEVMAdmin", "ScopedAcmeCertificate"]
    hostnic        = local.inventory.lxc_links
    bpfdelegate    = { vmids = [], cmds = [], maps = [], progs = [], attachs = [] }
  }
}

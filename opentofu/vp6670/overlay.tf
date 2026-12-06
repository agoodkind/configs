module "overlay" {
  source = "../modules/overlay"

  ssh_host        = module.vp6670.host.management_fqdn
  node_name       = module.vp6670.host.name
  commit          = "c6427c4f65394859840db51ce3a05fbbf8f9dd82"
  guest_api       = true
  automation_user = module.contracts.shared_vars.proxmox_api_user
  sriov           = true
  acme_account    = local.acme_account
  acme_plugin     = local.acme_plugin

  container_options = {
    retained_roles = ["PVEAdmin", "AnsibleCT", "ansible-minimal", "SysModify", "PVEVMAdmin", "ScopedAcmeCertificate"]
    hostnic = {
      vmids = [for guest in local.containers : guest.vmid]
      links = [for guest in local.containers : guest.ifname]
    }
    bpfdelegate = { vmids = [], cmds = [], maps = [], progs = [], attachs = [] }
  }
}

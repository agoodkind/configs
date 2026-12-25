# This file defines node and container permissions that vp6670 uses for automation.

locals {
  root_path       = "/"
  sys_modify_role = "SysModify"

  # Explicit node grants replace roles that Proxmox would otherwise inherit from root.
  node_retained_roles = ["ScopedAcmeCertificate", "ScopedSRIOV"]

  hostnic_retained_roles = [
    "PVEAdmin",
    local.sys_modify_role,
    "PVEVMAdmin",
    "ScopedAcmeCertificate",
    "ScopedContainerFeatures",
    "ScopedGuestExec",
    "ScopedVsock",
  ]
}

resource "proxmox_acl" "sys_modify_user" {
  provider = proxmox.access

  user_id   = module.contracts.shared_vars.proxmox_api_user
  path      = local.root_path
  role_id   = local.sys_modify_role
  propagate = true
}

resource "proxmox_acl" "sys_modify_token" {
  provider = proxmox.access

  token_id  = module.contracts.proxmox_token_principal
  path      = local.root_path
  role_id   = local.sys_modify_role
  propagate = true
}

resource "proxmox_virtual_environment_role" "access_network" {
  provider = proxmox.access

  role_id    = "ScopedAccessNetwork"
  privileges = ["Sys.AccessNetwork"]
}

resource "proxmox_acl" "node" {
  provider = proxmox.access
  for_each = local.node_roles

  user_id   = module.contracts.shared_vars.proxmox_api_user
  path      = "/nodes/${local.host.name}"
  role_id   = each.value
  propagate = false

  depends_on = [module.overlay_sriov]
}

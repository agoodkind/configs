# This file defines node image-download permissions that r640 grants to automation user and host token.

resource "proxmox_virtual_environment_role" "access_network" {
  provider = proxmox.access

  role_id    = "ScopedAccessNetwork"
  privileges = ["Sys.AccessNetwork"]
}

resource "proxmox_acl" "node_access_network_user" {
  provider = proxmox.access

  user_id   = local.automation_user
  path      = "/nodes/${local.host.name}"
  role_id   = proxmox_virtual_environment_role.access_network.role_id
  propagate = false
}

resource "proxmox_acl" "node_access_network_token" {
  provider = proxmox.access

  token_id  = local.automation_token_principal
  path      = "/nodes/${local.host.name}"
  role_id   = proxmox_virtual_environment_role.access_network.role_id
  propagate = false

  depends_on = [proxmox_acl.node_access_network_user]
}

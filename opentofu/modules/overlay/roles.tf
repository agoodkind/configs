# This file defines base scoped Proxmox roles and ACLs that host workspaces use to grant overlay privileges without root API access.

locals {
  token_acl_key_format = "%s/%s"
  host_network_role    = "ScopedHostNetwork"
  host_network_path    = "/"
  host_network_privileges = [
    "Sys.HostNetwork.Audit",
    "Sys.HostNetwork.Modify",
  ]

  base_roles = {
    ScopedGuestExec = {
      path = "/"
      privileges = [
        "VM.Guest.Exec",
        "VM.Guest.FileRead",
        "VM.Guest.FileWrite",
      ]
    }
    ScopedContainerFeatures = {
      path = "/"
      privileges = [
        "VM.Config.Nesting",
        "VM.Config.Keyctl",
      ]
    }
    ScopedVsock = {
      path = "/"
      privileges = [
        "VM.Config.Vsock",
      ]
    }
    ScopedAcmeAccount = {
      path = "/acme/accounts/${var.acme_account}"
      privileges = [
        "Sys.ACME.Account.Audit",
        "Sys.ACME.Account.Create",
        "Sys.ACME.Account.Modify",
        "Sys.ACME.Account.Remove",
      ]
    }
    ScopedAcmePlugin = {
      path = "/acme/plugins/${var.acme_plugin}"
      privileges = [
        "Sys.ACME.Plugin.Audit",
        "Sys.ACME.Plugin.Create",
        "Sys.ACME.Plugin.Modify",
        "Sys.ACME.Plugin.Remove",
        "Sys.ACME.Plugin.Secret.Modify",
      ]
    }
    ScopedAcmeCertificate = {
      path = "/"
      privileges = [
        "Sys.ACME.Certificate.Order",
        "Sys.ACME.Certificate.Renew",
        "Sys.ACME.Certificate.Revoke",
        "Sys.ACME.Config.Audit",
        "Sys.ACME.Config.Account.Modify",
        "Sys.ACME.Config.Domain.Modify",
        "Sys.ACME.Config.Domain.Remove",
      ]
    }
  }
}

resource "proxmox_virtual_environment_role" "role" {
  for_each = local.roles

  role_id    = each.key
  privileges = each.value.privileges

  depends_on = [terraform_data.apply]
}

resource "proxmox_acl" "role" {
  for_each = local.user_role_acls

  user_id   = each.value.user_id
  path      = each.value.path
  role_id   = proxmox_virtual_environment_role.role[each.key].role_id
  propagate = true
}

resource "proxmox_acl" "token_role" {
  for_each = local.token_role_acls

  token_id  = each.value.token_id
  path      = each.value.path
  role_id   = proxmox_virtual_environment_role.role[each.value.role_id].role_id
  propagate = true
}

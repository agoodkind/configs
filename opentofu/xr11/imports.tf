# This file defines imports that XR11 uses to adopt existing ACME, storage, and overlay resources in Terrakube.

locals {
  overlay_import_paths = {
    ScopedGuestExec         = "/"
    ScopedContainerFeatures = "/"
    ScopedVsock             = "/"
    ScopedAcmeAccount       = "/acme/accounts/${local.acme_account}"
    ScopedAcmePlugin        = "/acme/plugins/${local.acme_plugin}"
    ScopedAcmeCertificate   = "/"
  }
}

import {
  to = proxmox_acme_account.host
  id = local.acme_account
}

import {
  to = proxmox_acme_dns_plugin.host
  id = local.acme_plugin
}

import {
  to = proxmox_storage_directory.local
  id = local.local_storage_id
}

import {
  for_each = local.overlay_import_paths
  to       = module.overlay.proxmox_virtual_environment_role.role[each.key]
  id       = each.key
}

import {
  for_each = local.overlay_import_paths
  to       = module.overlay.proxmox_acl.role[each.key]
  id       = "${each.value}?${module.contracts.shared_vars.proxmox_api_user}?${each.key}"
}

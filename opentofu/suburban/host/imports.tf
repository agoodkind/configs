# This file defines temporary imports for existing Proxmox overlay roles and ACLs.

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
  for_each = local.overlay_import_paths
  to       = module.overlay["suburban"].proxmox_virtual_environment_role.role[each.key]
  id       = each.key
}

import {
  for_each = local.overlay_import_paths
  to       = module.overlay["suburban"].proxmox_acl.role[each.key]
  id       = "${each.value}?${module.contracts.shared_vars.proxmox_api_user}?${each.key}"
}

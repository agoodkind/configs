# This file defines one-time imports that xr11 uses to adopt existing Proxmox host, ACME, storage, and overlay resources into Terrakube state.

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
  id = "local"
}

import {
  to = pveguest_host_network_interface.management
  id = local.host.management_interface_id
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

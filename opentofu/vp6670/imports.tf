# This file defines temporary state moves and imports that vp6670 uses to adopt existing overlay files, roles, and ACLs without recreating them.

moved {
  from = module.overlay.remote_file.files["pve-overlay"]
  to   = module.overlay.remote_file.script
}

moved {
  from = module.overlay.remote_file.files["patches/pve-access-control.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-access-control.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/pve-container.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-container.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/pve-http-server.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-http-server.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/pve-manager-acme.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-manager-acme.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/pve-manager.patch"]
  to   = module.overlay.remote_file.patches["patches/pve-manager.patch"]
}

moved {
  from = module.overlay.remote_file.files["patches/qemu-server.patch"]
  to   = module.overlay.remote_file.patches["patches/qemu-server.patch"]
}

locals {
  overlay_import_paths = {
    ScopedGuestExec         = "/"
    ScopedContainerFeatures = "/"
    ScopedVsock             = "/"
    ScopedAcmeAccount       = "/acme/accounts/${local.acme_account}"
    ScopedAcmePlugin        = "/acme/plugins/${local.acme_plugin}"
    ScopedAcmeCertificate   = "/"
  }

  overlay_sriov_import_paths = {
    ScopedSRIOV      = "/"
    ScopedPCIMapping = "/mapping/pci"
  }

  overlay_hostnic_vm_imports = {
    for pair in setproduct(
      distinct(local.inventory.lxc_links.vmids),
      distinct(concat(local.hostnic_retained_roles, ["ScopedHostNic"])),
    ) :
    "${pair[0]}/${pair[1]}" => {
      vmid    = pair[0]
      role_id = pair[1]
    }
  }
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

import {
  for_each = local.overlay_sriov_import_paths
  to       = module.overlay_sriov.proxmox_virtual_environment_role.role[each.key]
  id       = each.key
}

import {
  for_each = local.overlay_sriov_import_paths
  to       = module.overlay_sriov.proxmox_acl.role[each.key]
  id       = "${each.value}?${module.contracts.shared_vars.proxmox_api_user}?${each.key}"
}

import {
  to = module.overlay_hostnic.proxmox_virtual_environment_role.hostnic
  id = "ScopedHostNic"
}

import {
  to = module.overlay_hostnic.proxmox_virtual_environment_role.hostnic_use
  id = "ScopedHostNicUse"
}

import {
  for_each = toset(local.inventory.lxc_links.links)
  to       = module.overlay_hostnic.proxmox_acl.link[each.value]
  id       = "/hostnic/${each.value}?${module.contracts.shared_vars.proxmox_api_user}?ScopedHostNicUse"
}

import {
  for_each = local.overlay_hostnic_vm_imports
  to       = module.overlay_hostnic.proxmox_acl.vm[each.key]
  id       = "/vms/${each.value.vmid}?${module.contracts.shared_vars.proxmox_api_user}?${each.value.role_id}"
}

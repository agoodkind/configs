# This file defines SR-IOV and PCI mapping Proxmox roles and ACLs that host workspaces use to authorize virtual function management.

terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.116.0"
    }
  }
}

variable "automation_user" {
  description = "Proxmox user that receives SR-IOV and PCI mapping roles."
  type        = string
}

locals {
  roles = {
    ScopedSRIOV = {
      path       = "/"
      privileges = ["Sys.SRIOV.Audit", "Sys.SRIOV.Modify"]
    }
    ScopedPCIMapping = {
      path       = "/mapping/pci"
      privileges = ["Mapping.Audit", "Mapping.Use", "Mapping.Modify"]
    }
  }
}

resource "proxmox_virtual_environment_role" "role" {
  for_each = local.roles

  role_id    = each.key
  privileges = each.value.privileges
}

resource "proxmox_acl" "role" {
  for_each = local.roles

  user_id   = var.automation_user
  path      = each.value.path
  role_id   = proxmox_virtual_environment_role.role[each.key].role_id
  propagate = true
}

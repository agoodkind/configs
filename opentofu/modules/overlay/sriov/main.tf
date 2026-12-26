# This file defines SR-IOV and PCI mapping Proxmox roles that host workspaces create for virtual function management.

terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.116.0"
    }
  }
}

locals {
  roles = {
    ScopedSRIOV = {
      privileges = ["Sys.SRIOV.Audit", "Sys.SRIOV.Modify"]
    }
    ScopedPCIMapping = {
      privileges = ["Mapping.Audit", "Mapping.Use", "Mapping.Modify"]
    }
  }
}

resource "proxmox_virtual_environment_role" "role" {
  for_each = local.roles

  role_id    = each.key
  privileges = each.value.privileges
}

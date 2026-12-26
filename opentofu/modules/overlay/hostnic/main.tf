# This file defines hostnic Proxmox roles that host workspaces create to attach host network interfaces to containers.

terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.116.0"
    }
  }
}

locals {
  hostnic_role_name = "ScopedHostNic"
}

resource "proxmox_virtual_environment_role" "hostnic" {
  role_id    = local.hostnic_role_name
  privileges = ["VM.Config.HostNIC"]
}

resource "proxmox_virtual_environment_role" "hostnic_use" {
  role_id    = "ScopedHostNicUse"
  privileges = ["Sys.HostNIC.Use"]
}

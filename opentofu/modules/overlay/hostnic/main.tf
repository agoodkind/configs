# This file defines hostnic Proxmox roles and ACLs that host workspaces use to attach host network interfaces to containers.

terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.116.0"
    }
  }
}

variable "automation_user" {
  description = "Proxmox user that receives hostnic roles and ACLs."
  type        = string
}

variable "vmids" {
  description = "Container VMIDs that receive hostnic and retained roles."
  type        = list(number)
}

variable "links" {
  description = "Host network interface names that receive ScopedHostNicUse ACLs."
  type        = list(string)
}

variable "retained_roles" {
  description = "Inherited Proxmox roles re-applied on each container path so user ACL specificity does not drop them."
  type        = list(string)
}

locals {
  hostnic_role_name = "ScopedHostNic"

  vm_role_ids = distinct(concat(var.retained_roles, [local.hostnic_role_name]))

  vm_acls = {
    for pair in setproduct(distinct(var.vmids), local.vm_role_ids) :
    "${pair[0]}/${pair[1]}" => {
      path    = "/vms/${pair[0]}"
      role_id = pair[1]
    }
  }
}

resource "proxmox_virtual_environment_role" "hostnic" {
  role_id    = local.hostnic_role_name
  privileges = ["VM.Config.HostNIC"]
}

resource "proxmox_virtual_environment_role" "hostnic_use" {
  role_id    = "ScopedHostNicUse"
  privileges = ["Sys.HostNIC.Use"]
}

resource "proxmox_acl" "link" {
  for_each = toset(var.links)

  user_id   = var.automation_user
  path      = "/hostnic/${each.value}"
  role_id   = proxmox_virtual_environment_role.hostnic_use.role_id
  propagate = true
}

resource "proxmox_acl" "vm" {
  for_each = local.vm_acls

  user_id   = var.automation_user
  path      = each.value.path
  role_id   = each.value.role_id
  propagate = true

  depends_on = [proxmox_virtual_environment_role.hostnic]
}

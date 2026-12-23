# This file defines scoped privileges that deployment accounts use to manage selected ports and node DNS settings.

variable "automation_user" {
  type = string
}

variable "ethernet_interfaces" {
  description = "Physical interface names grouped by Proxmox node."
  type        = map(set(string))
  default     = {}
}

variable "dns_node" {
  description = "Proxmox node that grants DNS access."
  type        = string
  default     = null
}

locals {
  ethernet_path = "/nodes/%s/network/%s"
}

resource "proxmox_virtual_environment_role" "ethernet" {
  role_id    = "ScopedEthernet"
  privileges = ["Sys.Ethernet.Audit", "Sys.Ethernet.Modify"]

  depends_on = [terraform_data.apply]
}

resource "proxmox_acl" "ethernet" {
  for_each = local.ethernet_paths

  user_id   = var.automation_user
  path      = each.value
  role_id   = proxmox_virtual_environment_role.ethernet.role_id
  propagate = false
}

resource "proxmox_virtual_environment_role" "dns" {
  role_id    = "ScopedDNS"
  privileges = ["Sys.DNS.Audit", "Sys.DNS.Modify"]

  depends_on = [terraform_data.apply]
}

resource "proxmox_acl" "dns" {
  for_each = toset(compact([var.dns_node]))

  user_id   = var.automation_user
  path      = "/nodes/${each.value}"
  role_id   = proxmox_virtual_environment_role.dns.role_id
  propagate = false
}

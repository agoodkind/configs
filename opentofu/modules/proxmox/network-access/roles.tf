# This file defines scoped privileges that deployment accounts use to manage selected ports and node DNS settings.

variable "automation_user" {
  type    = string
  default = null
}

variable "automation_tokens" {
  description = "Privilege-separated Proxmox API tokens that receive Ethernet and DNS roles."
  type        = set(string)
  default     = []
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
  ethernet_path        = "/nodes/%s/network/%s"
  dns_path_format      = "/nodes/%s"
  token_acl_key_format = "%s/%s"
}

resource "proxmox_virtual_environment_role" "ethernet" {
  role_id    = "ScopedEthernet"
  privileges = ["Sys.Ethernet.Audit", "Sys.Ethernet.Modify"]

  depends_on = [terraform_data.apply]
}

resource "proxmox_acl" "ethernet" {
  for_each = local.user_ethernet_acls

  user_id   = each.value.user_id
  path      = each.value.path
  role_id   = proxmox_virtual_environment_role.ethernet.role_id
  propagate = false
}

resource "proxmox_acl" "token_ethernet" {
  for_each = local.token_ethernet_acls

  token_id  = each.value.token_id
  path      = each.value.path
  role_id   = proxmox_virtual_environment_role.ethernet.role_id
  propagate = false
}

resource "proxmox_virtual_environment_role" "dns" {
  role_id    = "ScopedDNS"
  privileges = ["Sys.DNS.Audit", "Sys.DNS.Modify"]

  depends_on = [terraform_data.apply]
}

resource "proxmox_acl" "dns" {
  for_each = local.user_dns_acls

  user_id   = each.value.user_id
  path      = each.value.path
  role_id   = proxmox_virtual_environment_role.dns.role_id
  propagate = false
}

resource "proxmox_acl" "token_dns" {
  for_each = local.token_dns_acls

  token_id  = each.value.token_id
  path      = each.value.path
  role_id   = proxmox_virtual_environment_role.dns.role_id
  propagate = false
}

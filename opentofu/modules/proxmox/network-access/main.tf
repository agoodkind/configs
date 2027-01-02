# This file defines network patches that Proxmox hosts use to authorize Ethernet and DNS operations separately.

terraform {
  required_providers {
    http    = { source = "hashicorp/http", version = ">= 3.0" }
    linux   = { source = "registry.tf.infra.goodkind.io/goodkind/linux", version = ">= 1.3.5" }
    proxmox = { source = "bpg/proxmox", version = ">= 0.116.0" }
  }
}

locals {
  overlay_version = "v0.0.8"
  patch_sources = [
    "pve-access-control-95-host-network.patch",
    "pve-manager-50-host-network.patch",
  ]
  patch_separator   = ""
  apply_command     = "/usr/local/sbin/pve-overlay apply"
  patch_trigger_key = "patch"
}

data "http" "patch" {
  for_each = toset(local.patch_sources)
  url      = "https://raw.githubusercontent.com/agoodkind/proxmox-overlays/${local.overlay_version}/patches/${each.value}"
}

# The installer reads this file after both base patches in alphabetical order.
resource "linux_file" "network" {
  path    = "/usr/local/share/pve-overlay-pve-network.patch"
  content = local.patch_content
  mode    = "0644"
  owner   = "root"
  group   = "root"
}

resource "linux_command" "apply" {
  create   = local.apply_command
  update   = local.apply_command
  triggers = local.apply_triggers

  depends_on = [linux_file.network]
}

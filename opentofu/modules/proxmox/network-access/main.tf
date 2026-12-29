# This file defines network patches that Proxmox hosts use to authorize Ethernet and DNS operations separately.

terraform {
  required_providers {
    http    = { source = "hashicorp/http", version = ">= 3.0" }
    linux   = { source = "registry.tf.infra.goodkind.io/goodkind/linux", version = ">= 1.3.5" }
    proxmox = { source = "bpg/proxmox", version = ">= 0.116.0" }
  }
}

variable "ssh_host" {
  type = string
}

variable "ssh_private_key" {
  type      = string
  sensitive = true
  ephemeral = true
}

locals {
  overlay_version = "v0.0.7"
  patch_sources = [
    "pve-access-control-95-host-network.patch",
    "pve-manager-50-host-network.patch",
  ]
  patch_separator = ""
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

resource "terraform_data" "apply" {
  triggers_replace = sha256(linux_file.network.content)

  connection {
    type        = "ssh"
    host        = var.ssh_host
    user        = "root"
    private_key = var.ssh_private_key
  }

  provisioner "remote-exec" {
    inline = ["/usr/local/sbin/pve-overlay apply"]
  }
}

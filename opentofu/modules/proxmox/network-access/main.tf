# This file defines network patches that Proxmox hosts use to authorize Ethernet and DNS operations separately.

terraform {
  required_providers {
    http    = { source = "hashicorp/http", version = ">= 3.0" }
    proxmox = { source = "bpg/proxmox", version = ">= 0.116.0" }
    remote  = { source = "tenstad/remote", version = ">= 0.2.1" }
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

variable "remote_file_auth" {
  description = "SSH credentials for remote_file resources, supplied directly or by environment variable name."
  type = object({
    private_key         = optional(string)
    private_key_env_var = optional(string)
  })
}

locals {
  overlay_version = "v0.0.6"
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
resource "remote_file" "network" {
  conn {
    host                = var.ssh_host
    user                = "root"
    private_key         = var.remote_file_auth.private_key
    private_key_env_var = var.remote_file_auth.private_key_env_var
  }

  path        = "/usr/local/share/pve-overlay-pve-network.patch"
  content     = local.patch_content
  permissions = "0644"
}

resource "terraform_data" "apply" {
  triggers_replace = sha256(remote_file.network.content)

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

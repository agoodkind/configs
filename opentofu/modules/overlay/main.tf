# This file defines Proxmox overlay patch downloads and installation steps that host workspaces use to apply Perl module overlays.

terraform {
  required_providers {
    http = {
      source  = "hashicorp/http"
      version = ">= 3.0"
    }
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.116.0"
    }
    remote = {
      source  = "tenstad/remote"
      version = ">= 0.2.1"
    }
  }
}

variable "ssh_host" {
  description = "Host name or address of a hypervisor for root SSH."
  type        = string
}

variable "remote_host" {
  description = "Host address formatted for remote_file SSH connections, with brackets around IPv6 literals."
  type        = string
}

variable "ssh_private_key" {
  description = "OpenSSH private key for root SSH access to a hypervisor."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "remote_file_auth" {
  description = "SSH credentials for remote_file resources, supplied directly or by environment variable name."
  type = object({
    private_key         = optional(string)
    private_key_env_var = optional(string)
  })
}

variable "automation_user" {
  description = "Proxmox user that receives scoped overlay roles."
  type        = string
}

variable "acme_account" {
  description = "Name of an ACME account that automation_user manages."
  type        = string
}

variable "acme_plugin" {
  description = "Identifier of an ACME DNS plugin that automation_user manages."
  type        = string
}

variable "host_network_node" {
  description = "Proxmox node that uses API-managed uplink settings."
  type        = string
  default     = null
}

locals {
  patch_separator = ""
  overlay_version = "v0.0.6"
  source          = "https://raw.githubusercontent.com/agoodkind/proxmox-overlays/${local.overlay_version}"
  script          = "/usr/local/sbin/pve-overlay"

  template_directory = "/usr/local/share/pve-overlay/templates"
  template_sources = toset([
    "templates/apt-hook.conf",
    "templates/upgrade-conflict.eml",
  ])

  script_source = "pve-overlay"

  host_network_patches = {
    "patches/pve-access-control.patch" = "patches/pve-access-control-95-host-network.patch"
    "patches/pve-manager.patch"        = "patches/pve-manager-50-host-network.patch"
  }

  base_patch_sources = {
    "patches/pve-access-control.patch" = [
      "patches/pve-access-control-10-acme.patch",
      "patches/pve-access-control-20-container-features.patch",
      "patches/pve-access-control-30-vsock.patch",
      "patches/pve-access-control-40-guest-api.patch",
      "patches/pve-access-control-50-bpfdelegate.patch",
      "patches/pve-access-control-60-hostnic.patch",
      "patches/pve-access-control-70-kernel-modules.patch",
      "patches/pve-access-control-80-host-artifacts.patch",
      "patches/pve-access-control-90-sriov.patch",
    ]
    "patches/pve-container.patch" = [
      "patches/pve-container-10-features.patch",
      "patches/pve-container-20-guest-api.patch",
      "patches/pve-container-30-bpfdelegate.patch",
      "patches/pve-container-40-hostnic.patch",
    ]
    "patches/pve-http-server.patch"  = ["patches/pve-http-server.patch"]
    "patches/pve-manager-acme.patch" = ["patches/pve-manager-10-acme.patch"]
    "patches/pve-manager.patch" = [
      "patches/pve-manager-20-kernel-modules.patch",
      "patches/pve-manager-30-host-artifacts.patch",
      "patches/pve-manager-31-host-secrets.patch",
      "patches/pve-manager-32-host-units.patch",
      "patches/pve-manager-40-sriov.patch",
    ]
    "patches/qemu-server.patch" = [
      "patches/qemu-server-10-vsock.patch",
      "patches/qemu-server-20-guest-api.patch",
      "patches/qemu-server-30-sriov.patch",
    ]
  }
}

data "http" "files" {
  for_each = local.overlay_files

  url = "${local.source}/${each.key}"
}

resource "terraform_data" "template_directory" {
  connection {
    type        = "ssh"
    host        = var.ssh_host
    user        = "root"
    private_key = var.ssh_private_key
  }

  provisioner "remote-exec" {
    inline = ["install -d -m 0755 -o root -g root ${local.template_directory}"]
  }
}

resource "remote_file" "templates" {
  for_each = local.template_sources

  conn {
    host                = var.remote_host
    user                = "root"
    private_key         = var.remote_file_auth.private_key
    private_key_env_var = var.remote_file_auth.private_key_env_var
  }

  path        = "${local.template_directory}/${basename(each.key)}"
  content     = data.http.files[each.key].response_body
  permissions = "0644"

  depends_on = [terraform_data.template_directory]
}

resource "remote_file" "script" {
  conn {
    host                = var.remote_host
    user                = "root"
    private_key         = var.remote_file_auth.private_key
    private_key_env_var = var.remote_file_auth.private_key_env_var
  }

  path        = local.script
  content     = data.http.files[local.script_source].response_body
  permissions = "0755"

  depends_on = [remote_file.templates]
}

resource "remote_file" "patches" {
  for_each = local.patch_sources

  conn {
    host                = var.remote_host
    user                = "root"
    private_key         = var.remote_file_auth.private_key
    private_key_env_var = var.remote_file_auth.private_key_env_var
  }

  path        = "/usr/local/share/pve-overlay-${trimprefix(each.key, "patches/")}"
  content     = local.patch_contents[each.key]
  permissions = "0644"

  depends_on = [remote_file.templates]
}

resource "terraform_data" "apply" {
  triggers_replace = local.overlay_hashes

  connection {
    type        = "ssh"
    host        = var.ssh_host
    user        = "root"
    private_key = var.ssh_private_key
  }

  provisioner "remote-exec" {
    inline = ["${local.script} apply"]
  }
}

output "apply_id" {
  description = "Identifier that tracks completed overlay patch runs."
  value       = terraform_data.apply.id
}

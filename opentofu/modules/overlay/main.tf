# This file defines Proxmox overlay patch downloads and installation steps that host workspaces use to apply Perl module overlays.

terraform {
  required_providers {
    http = {
      source  = "hashicorp/http"
      version = ">= 3.0"
    }
    linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.116.0"
    }
  }
}

variable "ssh_host" {
  description = "Host name or address of a hypervisor for root SSH."
  type        = string
}

variable "ssh_port" {
  description = "TCP port for root SSH access to a hypervisor."
  type        = number
  default     = 22
}

variable "ssh_private_key" {
  description = "OpenSSH private key for root SSH access to a hypervisor."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "automation_user" {
  description = "Optional Proxmox user that receives scoped overlay roles."
  type        = string
  default     = null
}

variable "automation_tokens" {
  description = "Privilege-separated Proxmox API tokens that receive scoped overlay roles."
  type        = set(string)
  default     = []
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
  overlay_version = "v0.0.7"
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

resource "linux_file" "templates" {
  for_each = local.template_sources

  path           = "${local.template_directory}/${basename(each.key)}"
  content        = data.http.files[each.key].response_body
  mode           = "0644"
  owner          = "root"
  group          = "root"
  create_parents = true
}

resource "linux_file" "script" {
  path    = local.script
  content = data.http.files[local.script_source].response_body
  mode    = "0755"
  owner   = "root"
  group   = "root"

  depends_on = [linux_file.templates]
}

resource "linux_file" "patches" {
  for_each = local.patch_sources

  path    = "/usr/local/share/pve-overlay-${trimprefix(each.key, "patches/")}"
  content = local.patch_contents[each.key]
  mode    = "0644"
  owner   = "root"
  group   = "root"

  depends_on = [linux_file.templates]
}

resource "terraform_data" "apply" {
  triggers_replace = local.overlay_hashes

  connection {
    type        = "ssh"
    host        = var.ssh_host
    port        = var.ssh_port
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

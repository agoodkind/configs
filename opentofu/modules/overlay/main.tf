# This file defines Proxmox overlay patches and base scoped roles that host workspaces use to grant automation privileges without root API access.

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
}

variable "commit" {
  description = "Commit SHA from agoodkind/proxmox-overlays that this hypervisor installs."
  type        = string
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

variable "base_patch_sources" {
  description = "Additional or replacement ordered lists of repository-relative .patch paths per flat patch destination."
  type        = map(list(string))
  default     = {}
  nullable    = false
}

locals {
  source = "https://raw.githubusercontent.com/agoodkind/proxmox-overlays/${var.commit}"
  script = "/usr/local/sbin/pve-overlay"

  template_directory = "/usr/local/share/pve-overlay/templates"
  template_sources = toset([
    "templates/apt-hook.conf",
    "templates/upgrade-conflict.eml",
  ])

  script_source = "pve-overlay"

  patch_sources = merge({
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
      "patches/pve-manager-33-installed-source.patch",
      "patches/pve-manager-40-sriov.patch",
    ]
    "patches/qemu-server.patch" = [
      "patches/qemu-server-10-vsock.patch",
      "patches/qemu-server-20-guest-api.patch",
      "patches/qemu-server-30-sriov.patch",
    ]
  }, var.base_patch_sources)

  roles = {
    ScopedGuestExec = {
      path = "/"
      privileges = [
        "VM.Guest.Exec",
        "VM.Guest.FileRead",
        "VM.Guest.FileWrite",
      ]
    }
    ScopedContainerFeatures = {
      path = "/"
      privileges = [
        "VM.Config.Nesting",
        "VM.Config.Keyctl",
      ]
    }
    ScopedVsock = {
      path = "/"
      privileges = [
        "VM.Config.Vsock",
      ]
    }
    ScopedAcmeAccount = {
      path = "/acme/accounts/${var.acme_account}"
      privileges = [
        "Sys.ACME.Account.Audit",
        "Sys.ACME.Account.Create",
        "Sys.ACME.Account.Modify",
        "Sys.ACME.Account.Remove",
      ]
    }
    ScopedAcmePlugin = {
      path = "/acme/plugins/${var.acme_plugin}"
      privileges = [
        "Sys.ACME.Plugin.Audit",
        "Sys.ACME.Plugin.Create",
        "Sys.ACME.Plugin.Modify",
        "Sys.ACME.Plugin.Remove",
        "Sys.ACME.Plugin.Secret.Modify",
      ]
    }
    ScopedAcmeCertificate = {
      path = "/"
      privileges = [
        "Sys.ACME.Certificate.Order",
        "Sys.ACME.Certificate.Renew",
        "Sys.ACME.Certificate.Revoke",
        "Sys.ACME.Config.Audit",
        "Sys.ACME.Config.Account.Modify",
        "Sys.ACME.Config.Domain.Modify",
        "Sys.ACME.Config.Domain.Remove",
      ]
    }
  }
}

data "http" "files" {
  for_each = setunion(toset([local.script_source]), toset(flatten(values(local.patch_sources))), local.template_sources)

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
    host        = var.remote_host
    user        = "root"
    private_key = var.ssh_private_key
  }

  path        = "${local.template_directory}/${basename(each.key)}"
  content     = data.http.files[each.key].response_body
  permissions = "0644"

  depends_on = [terraform_data.template_directory]
}

resource "remote_file" "script" {
  conn {
    host        = var.remote_host
    user        = "root"
    private_key = var.ssh_private_key
  }

  path        = local.script
  content     = data.http.files[local.script_source].response_body
  permissions = "0755"

  depends_on = [remote_file.templates]
}

resource "remote_file" "patches" {
  for_each = local.patch_sources

  conn {
    host        = var.remote_host
    user        = "root"
    private_key = var.ssh_private_key
  }

  path        = "/usr/local/share/pve-overlay-${trimprefix(each.key, "patches/")}"
  content     = join("", [for source in each.value : data.http.files[source].response_body])
  permissions = "0644"

  depends_on = [remote_file.templates]
}

resource "terraform_data" "apply" {
  triggers_replace = [
    for file in merge({ (local.script_source) = remote_file.script }, remote_file.patches, remote_file.templates) : sha256(file.content)
  ]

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

resource "proxmox_virtual_environment_role" "role" {
  for_each = local.roles

  role_id    = each.key
  privileges = each.value.privileges

  depends_on = [terraform_data.apply]
}

resource "proxmox_acl" "role" {
  for_each = local.roles

  user_id   = var.automation_user
  path      = each.value.path
  role_id   = proxmox_virtual_environment_role.role[each.key].role_id
  propagate = true
}

output "apply_id" {
  description = "Identifier that tracks completed overlay patch runs."
  value       = terraform_data.apply.id
}

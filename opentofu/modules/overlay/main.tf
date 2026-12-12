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
  triggers_replace = concat(
    [for file in remote_file.patches : sha256(file.content)],
    [sha256(remote_file.script.content)],
    [for file in remote_file.templates : sha256(file.content)],
  )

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

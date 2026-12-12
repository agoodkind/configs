# This file defines GRUB kernel command line configuration and boot refresh steps that host workspaces use to enable boot console messages.

terraform {
  required_providers {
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

variable "cmdline_linux_default" {
  description = "Kernel command line written to GRUB_CMDLINE_LINUX_DEFAULT in /etc/default/grub.d/boot-messages.cfg."
  type        = string
}

resource "remote_file" "grub_boot_messages" {
  conn {
    host        = var.remote_host
    user        = "root"
    private_key = var.ssh_private_key
  }

  path        = "/etc/default/grub.d/boot-messages.cfg"
  content     = "GRUB_CMDLINE_LINUX_DEFAULT=\"${var.cmdline_linux_default}\"\n"
  permissions = "0644"
}

resource "terraform_data" "grub_refresh" {
  triggers_replace = [
    sha256(remote_file.grub_boot_messages.content),
  ]

  connection {
    type        = "ssh"
    host        = var.ssh_host
    user        = "root"
    private_key = var.ssh_private_key
  }

  provisioner "remote-exec" {
    script = "${path.module}/files/refresh-grub.sh"
  }
}

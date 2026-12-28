# This file defines GRUB kernel command line configuration and boot refresh steps that host workspaces use to enable boot console messages.

terraform {
  required_providers {
    linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
  }
}

variable "ssh_host" {
  description = "Host name or address of a hypervisor for root SSH."
  type        = string
}

variable "ssh_private_key" {
  description = "OpenSSH private key for root SSH access to a hypervisor."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "cmdline_linux_default" {
  description = "Kernel command line written to GRUB_CMDLINE_LINUX_DEFAULT in /etc/default/grub.d/boot-messages.cfg."
  type        = string
}

resource "linux_file" "grub_boot_messages" {
  path    = "/etc/default/grub.d/boot-messages.cfg"
  content = "GRUB_CMDLINE_LINUX_DEFAULT=\"${var.cmdline_linux_default}\"\n"
  mode    = "0644"
  owner   = "root"
  group   = "root"
}

resource "terraform_data" "grub_refresh" {
  triggers_replace = [
    sha256(linux_file.grub_boot_messages.content),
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

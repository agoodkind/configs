# This file defines GRUB kernel command line configuration and boot refresh steps that host workspaces use to enable boot console messages.

terraform {
  required_providers {
    linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
  }
}

variable "cmdline_linux_default" {
  description = "Kernel command line written to GRUB_CMDLINE_LINUX_DEFAULT in /etc/default/grub.d/boot-messages.cfg."
  type        = string
}

locals {
  path_join_format         = "%s/%s"
  grub_refresh_script_path = "files/refresh-grub.sh"
  grub_trigger_key         = "boot_messages"
}

resource "linux_file" "grub_boot_messages" {
  path    = "/etc/default/grub.d/boot-messages.cfg"
  content = "GRUB_CMDLINE_LINUX_DEFAULT=\"${var.cmdline_linux_default}\"\n"
  mode    = "0644"
  owner   = "root"
  group   = "root"
}

resource "linux_command" "grub_refresh" {
  create   = local.grub_refresh_script
  update   = local.grub_refresh_script
  triggers = local.grub_refresh_triggers

  depends_on = [linux_file.grub_boot_messages]
}

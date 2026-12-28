# This module installs a weekly timer that Proxmox host workspaces use to reboot only when installed updates require it.

terraform {
  required_providers {
    linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
  }
}

variable "schedule" {
  description = "systemd calendar expression for this host's weekly reboot window, in host local time."
  type        = string
}

resource "linux_file" "service" {
  path    = "/etc/systemd/system/reboot-if-required.service"
  mode    = "0644"
  owner   = "root"
  group   = "root"
  content = file("${path.module}/files/reboot-if-required.service")
}

resource "linux_file" "timer" {
  path  = "/etc/systemd/system/reboot-if-required.timer"
  mode  = "0644"
  owner = "root"
  group = "root"
  content = templatefile("${path.module}/files/reboot-if-required.timer.tftpl", {
    schedule = var.schedule
  })
}

resource "linux_systemd_unit" "timer" {
  name              = "reboot-if-required.timer"
  daemon_reload     = true
  enabled           = true
  active            = true
  revert_on_destroy = true
  triggers = {
    service = linux_file.service.sha256
    timer   = linux_file.timer.sha256
  }
}

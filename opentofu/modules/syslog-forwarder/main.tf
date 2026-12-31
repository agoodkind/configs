# This file installs rsyslog and configures RFC 5424 TCP log forwarding that Proxmox host workspaces use to send host logs to monitoring-k3s-1.

terraform {
  required_providers {
    linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
  }
}

variable "host_name" {
  description = "Hostname reported in forwarded RFC 5424 syslog messages."
  type        = string
}

variable "target" {
  description = "Hostname or IPv6 address of the syslog collector endpoint."
  type        = string
  default     = null
}

variable "port" {
  description = "TCP port of the syslog collector endpoint."
  type        = number
  default     = null
}

locals {
  rsyslog_package_name = "rsyslog"
  rsyslog_config_path  = "/etc/rsyslog.d/90-forward-otel.conf"
  rsyslog_unit_name    = "rsyslog.service"
  rsyslog_file_mode    = "0644"
  rsyslog_file_owner   = "root"
}

resource "linux_package" "rsyslog" {
  name = local.rsyslog_package_name
}

resource "linux_package" "rsyslog_tls" {
  name = "rsyslog-gnutls"

  depends_on = [linux_package.rsyslog]
}

resource "linux_file" "forwarder" {
  path  = local.rsyslog_config_path
  mode  = local.rsyslog_file_mode
  owner = local.rsyslog_file_owner
  group = local.rsyslog_file_owner
  content = templatefile("${path.module}/files/90-forward-otel.conf.tftpl", {
    host_name = var.host_name
    target    = local.effective_target
    port      = local.effective_port
  })

  depends_on = [linux_package.rsyslog_tls]
}

resource "linux_systemd_unit" "rsyslog" {
  name              = local.rsyslog_unit_name
  daemon_reload     = false
  enabled           = true
  active            = true
  revert_on_destroy = true
  triggers = {
    config = linux_file.forwarder.sha256
  }

  depends_on = [linux_file.forwarder]
}

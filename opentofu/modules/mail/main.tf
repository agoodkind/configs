# This file defines send-email APT package installation, mail environment, and per-host SMTP2GO msmtp configuration for Proxmox hosts.

terraform {
  required_providers {
    linux = {
      source  = "labbs/linux"
      version = "1.3.0"
    }
    goodkind-linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
    smtp2go = {
      source  = "registry.tf.infra.goodkind.io/goodkind/smtp2go"
      version = ">= 0.1.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.9.1"
    }
  }
}

locals {
  smtp_username_format = "host-%s"
  smtp_from_format     = "%s-mailer@%s"
  dot_separator        = "."
  hyphen_separator     = "-"
  password_length      = 32
  password_special     = false
}

variable "local_recipient" {
  type = string
}

variable "host_name" {
  type = string
}

variable "host_fqdn" {
  type = string
}

variable "mail_domain" {
  type = string
}

variable "smtp_host" {
  type = string
}

variable "smtp_port" {
  type = number
}

variable "password_version" {
  type    = number
  default = 1
}

resource "linux_file" "goodkind_apt_keyring" {
  path    = "/usr/share/keyrings/goodkind-archive-keyring.asc"
  content = file("${path.module}/files/goodkind-archive-keyring.asc")
  mode    = "0644"
}

resource "linux_file" "goodkind_apt_source" {
  path    = "/etc/apt/sources.list.d/goodkind.sources"
  content = file("${path.module}/files/goodkind.sources")
  mode    = "0644"
}

resource "linux_package" "send_email" {
  name = "send-email"

  depends_on = [
    linux_file.goodkind_apt_keyring,
    linux_file.goodkind_apt_source,
  ]
}

resource "linux_file" "mail_env" {
  path = "/etc/send-email/mail.env"
  content = templatefile("${path.module}/files/mail.env.tftpl", {
    local_recipient = var.local_recipient
  })
}

ephemeral "random_password" "smtp" {
  length  = local.password_length
  special = local.password_special
}

resource "smtp2go_user" "host" {
  username            = local.smtp_username
  password_wo         = ephemeral.random_password.smtp.result
  password_wo_version = var.password_version
}

resource "linux_file" "msmtprc" {
  provider = goodkind-linux

  path = "/etc/msmtprc"
  mode = "0600"
  content_wo = templatefile("${path.module}/files/msmtprc.tftpl", {
    host     = var.smtp_host
    port     = var.smtp_port
    from     = local.smtp_from
    username = local.smtp_username
    password = ephemeral.random_password.smtp.result
  })
  content_wo_version = var.password_version

  depends_on = [smtp2go_user.host]
}

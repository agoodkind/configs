# Host workspaces use these resources to manage mail accounts and install guest credentials.
terraform {
  required_providers {
    pveguest = {
      source  = "registry.tf.infra.goodkind.io/goodkind/pveguest"
      version = ">= 0.1.1"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.9.1"
    }
    smtp2go = {
      source  = "registry.tf.infra.goodkind.io/goodkind/smtp2go"
      version = ">= 0.1.0"
    }
  }
}

variable "node" {
  description = "Key of the hypervisor in the nodes map of the pveguest provider."
  type        = string
}

variable "vmid" {
  description = "Proxmox ID of the guest."
  type        = number
}

variable "kind" {
  description = "Guest kind, lxc or qemu."
  type        = string
}

variable "mail_relay" {
  type = object({
    username         = string
    host             = string
    port             = number
    from             = string
    password_version = number
  })
}

ephemeral "random_password" "smtp" {
  length  = 32
  special = false
}

resource "smtp2go_user" "smtp" {
  username            = var.mail_relay.username
  password_wo         = ephemeral.random_password.smtp.result
  password_wo_version = var.mail_relay.password_version
}

resource "pveguest_file" "msmtprc" {
  node = var.node
  vmid = var.vmid
  kind = var.kind

  path = "/etc/msmtprc"
  mode = "0600"
  content_wo = templatefile("${path.module}/files/msmtprc.tftpl", {
    host     = var.mail_relay.host
    port     = var.mail_relay.port
    from     = var.mail_relay.from
    username = var.mail_relay.username
    password = ephemeral.random_password.smtp.result
  })
  content_wo_version = var.mail_relay.password_version

  depends_on = [smtp2go_user.smtp]
}

terraform {
  required_providers {
    linux = {
      source  = "labbs/linux"
      version = "1.3.0"
    }
  }
}

variable "local_recipient" {
  type = string
}

resource "linux_file" "goodkind_apt_keyring" {
  path    = "/usr/share/keyrings/goodkind-archive-keyring.asc"
  content = file("${path.module}/goodkind-archive-keyring.asc")
  mode    = "0644"
}

resource "linux_file" "goodkind_apt_source" {
  path    = "/etc/apt/sources.list.d/goodkind.sources"
  content = file("${path.module}/goodkind.sources")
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
  content = templatefile("${path.module}/mail.env.tftpl", {
    local_recipient = var.local_recipient
  })
}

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

resource "linux_file" "mail_env" {
  path = "/etc/send-email/mail.env"
  content = templatefile("${path.module}/mail.env.tftpl", {
    local_recipient = var.local_recipient
  })
}

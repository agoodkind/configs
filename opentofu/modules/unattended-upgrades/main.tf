terraform {
  required_providers {
    linux = {
      source  = "registry.tf.infra.goodkind.io/goodkind/linux"
      version = ">= 1.3.5"
    }
  }
}

variable "mail_to" {
  type = string
}

resource "linux_package" "unattended_upgrades" {
  name = "unattended-upgrades"
}

resource "linux_package" "pydantic" {
  name = "python3-pydantic"
}

resource "linux_package" "jinja2" {
  name = "python3-jinja2"
}

resource "linux_file" "report_css" {
  path    = "/etc/unattended-upgrades/plugins/report.css"
  content = file("${path.module}/files/report.css")
  mode    = "0644"

  depends_on = [linux_package.unattended_upgrades]
}

resource "linux_file" "report_template" {
  path    = "/etc/unattended-upgrades/plugins/report.html.j2"
  content = file("${path.module}/files/report.html.j2")
  mode    = "0644"

  depends_on = [linux_package.unattended_upgrades]
}

resource "linux_file" "report_plugin" {
  path    = "/etc/unattended-upgrades/plugins/send_email.py"
  content = file("${path.module}/files/send_email.py")
  mode    = "0644"

  depends_on = [
    linux_package.unattended_upgrades,
    linux_package.pydantic,
    linux_package.jinja2,
    linux_file.report_css,
    linux_file.report_template,
  ]
}

resource "linux_file" "auto_upgrades" {
  path    = "/etc/apt/apt.conf.d/20auto-upgrades"
  content = file("${path.module}/files/20auto-upgrades")

  depends_on = [linux_file.report_plugin]
}

resource "linux_file" "local_settings" {
  path = "/etc/apt/apt.conf.d/52unattended-upgrades-local"
  content = templatefile("${path.module}/files/52unattended-upgrades-local.tftpl", {
    mail_to = var.mail_to
  })

  depends_on = [linux_file.report_plugin]
}

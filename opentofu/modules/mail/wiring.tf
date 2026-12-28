# This file derives per-host SMTP2GO username and sender address strings that modules/mail passes to smtp2go_user and msmtprc.

locals {
  smtp_username = format(
    local.smtp_username_format,
    replace(var.host_fqdn, local.dot_separator, local.hyphen_separator),
  )
  smtp_from = format(local.smtp_from_format, var.host_name, var.mail_domain)
}

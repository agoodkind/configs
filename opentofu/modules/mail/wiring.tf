# This file derives per-host SMTP2GO username and sender address strings that modules/mail passes to smtp2go_user and msmtprc.

locals {
  smtp_username = format(
    local.smtp_username_format,
    replace(var.host_fqdn, local.dot_separator, local.hyphen_separator),
  )
  smtp_from = format(local.smtp_from_format, var.host_name, var.mail_domain)

  sqv_checksum_entry   = regex(local.sqv_checksums_regex, data.http.sqv_checksums.response_body)
  sqv_deb_url          = format(local.sqv_url_format, local.sqv_release_base_url, local.sqv_checksum_entry.filename)
  sqv_deb_sha256       = local.sqv_checksum_entry.sha256
  sqv_install_triggers = { (local.sqv_trigger_key) = local.sqv_deb_sha256 }
}

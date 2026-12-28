# This file drops legacy pveguest_mail_relay guest resources from vp6670-infra state without deleting live SMTP2GO accounts or /etc/msmtprc files.

removed {
  from = module.base.pveguest_mail_relay.smtp
  lifecycle {
    destroy = false
  }
}

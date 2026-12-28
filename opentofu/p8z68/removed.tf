# This file drops legacy pveguest_mail_relay guest resources from p8z68 state without deleting live SMTP2GO accounts or /etc/msmtprc files.

removed {
  from = module.base.pveguest_mail_relay.smtp
  lifecycle {
    destroy = false
  }
}

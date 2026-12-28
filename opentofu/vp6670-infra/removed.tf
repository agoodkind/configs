# This file drops legacy pveguest_mail_relay guest resources from vp6670-infra state without deleting live SMTP2GO accounts or /etc/msmtprc files.

removed {
  from = module.base["infra-k3s-1"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base["infra-k3s-2"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

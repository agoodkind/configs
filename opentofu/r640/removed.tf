# This file drops legacy pveguest_mail_relay guest resources from r640 state without deleting live SMTP2GO accounts or /etc/msmtprc files.

removed {
  from = module.base["seaweedfs-r640"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base["tack-k3s-4"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base["tack-k3s-5"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base["tack-k3s-6"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

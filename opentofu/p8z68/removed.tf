# This file drops legacy pveguest_mail_relay guest resources from p8z68 state without deleting live SMTP2GO accounts or /etc/msmtprc files.

removed {
  from = module.base["clyde"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base["seaweedfs-qa"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base["tack-qa-k3s-1"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base["tack-qa-k3s-2"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

removed {
  from = module.base["tack-qa-k3s-3"].pveguest_mail_relay.smtp["smtp2go"]
  lifecycle {
    destroy = false
  }
}

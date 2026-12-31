# OpenTofu keeps existing mail accounts and guest files when separating mail setup.

moved {
  from = module.base["clyde"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["clyde"].smtp2go_user.smtp
}

moved {
  from = module.base["clyde"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["clyde"].pveguest_file.msmtprc
}

moved {
  from = module.base["tack-qa-k3s-1"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-qa-k3s-1"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-qa-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-qa-k3s-1"].pveguest_file.msmtprc
}

moved {
  from = module.base["tack-qa-k3s-2"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-qa-k3s-2"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-qa-k3s-2"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-qa-k3s-2"].pveguest_file.msmtprc
}

moved {
  from = module.base["tack-qa-k3s-3"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-qa-k3s-3"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-qa-k3s-3"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-qa-k3s-3"].pveguest_file.msmtprc
}

moved {
  from = module.base["storage-qa-k3s-1"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["storage-qa-k3s-1"].smtp2go_user.smtp
}

moved {
  from = module.base["storage-qa-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["storage-qa-k3s-1"].pveguest_file.msmtprc
}

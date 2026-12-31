# OpenTofu keeps existing mail accounts and guest files when separating mail setup.

moved {
  from = module.base["tack-k3s-4"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-k3s-4"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-k3s-4"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-k3s-4"].pveguest_file.msmtprc
}

moved {
  from = module.base["tack-k3s-5"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-k3s-5"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-k3s-5"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-k3s-5"].pveguest_file.msmtprc
}

moved {
  from = module.base["tack-k3s-6"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-k3s-6"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-k3s-6"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-k3s-6"].pveguest_file.msmtprc
}

moved {
  from = module.base["storage-k3s-1"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["storage-k3s-1"].smtp2go_user.smtp
}

moved {
  from = module.base["storage-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["storage-k3s-1"].pveguest_file.msmtprc
}

moved {
  from = module.base["storage-k3s-2"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["storage-k3s-2"].smtp2go_user.smtp
}

moved {
  from = module.base["storage-k3s-2"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["storage-k3s-2"].pveguest_file.msmtprc
}

moved {
  from = module.base["monitoring-k3s-1"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["monitoring-k3s-1"].smtp2go_user.smtp
}

moved {
  from = module.base["monitoring-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["monitoring-k3s-1"].pveguest_file.msmtprc
}

# OpenTofu keeps existing mail accounts and guest files when separating mail setup.

moved {
  from = module.base["infra-k3s-1"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["infra-k3s-1"].smtp2go_user.smtp
}

moved {
  from = module.base["infra-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["infra-k3s-1"].pveguest_file.msmtprc
}

moved {
  from = module.base["infra-k3s-2"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["infra-k3s-2"].smtp2go_user.smtp
}

moved {
  from = module.base["infra-k3s-2"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["infra-k3s-2"].pveguest_file.msmtprc
}

moved {
  from = module.base["infra-k3s-3"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["infra-k3s-3"].smtp2go_user.smtp
}

moved {
  from = module.base["infra-k3s-3"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["infra-k3s-3"].pveguest_file.msmtprc
}

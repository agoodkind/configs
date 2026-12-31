# OpenTofu retains host files and mail credentials when guest management separates.

moved {
  from = module.vm["tack-k3s-1"].linux_file.cloud_init
  to   = linux_file.cloud_init["tack-k3s-1"]
}

moved {
  from = module.base["tack-k3s-1"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-k3s-1"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-k3s-1"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-k3s-1"].pveguest_file.msmtprc
}

moved {
  from = module.vm["tack-k3s-2"].linux_file.cloud_init
  to   = linux_file.cloud_init["tack-k3s-2"]
}

moved {
  from = module.base["tack-k3s-2"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-k3s-2"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-k3s-2"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-k3s-2"].pveguest_file.msmtprc
}

moved {
  from = module.vm["tack-k3s-3"].linux_file.cloud_init
  to   = linux_file.cloud_init["tack-k3s-3"]
}

moved {
  from = module.base["tack-k3s-3"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["tack-k3s-3"].smtp2go_user.smtp
}

moved {
  from = module.base["tack-k3s-3"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["tack-k3s-3"].pveguest_file.msmtprc
}

moved {
  from = module.vm["storage-k3s-3"].linux_file.cloud_init
  to   = linux_file.cloud_init["storage-k3s-3"]
}

moved {
  from = module.base["storage-k3s-3"].smtp2go_user.smtp["smtp2go"]
  to   = module.guest_mail["storage-k3s-3"].smtp2go_user.smtp
}

moved {
  from = module.base["storage-k3s-3"].pveguest_file.msmtprc["smtp2go"]
  to   = module.guest_mail["storage-k3s-3"].pveguest_file.msmtprc
}

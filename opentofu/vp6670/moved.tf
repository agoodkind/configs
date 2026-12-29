# This file moves retired container 118 SMTP2GO user and hostnic option state to root addresses so removed.tf can forget both without blocked API calls.

moved {
  from = module.base["seaweedfs"].smtp2go_user.smtp["smtp2go"]
  to   = smtp2go_user.retired_seaweedfs
}

moved {
  from = pveguest_container_options.hostnic["seaweedfs"]
  to   = pveguest_container_options.retired_seaweedfs_hostnic
}

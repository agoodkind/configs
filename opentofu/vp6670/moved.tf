# This file moves retired container 118 SMTP2GO user state to a root address so removed.tf can forget it without calling /users/smtp/remove.

moved {
  from = module.base["seaweedfs"].smtp2go_user.smtp["smtp2go"]
  to   = smtp2go_user.retired_seaweedfs
}

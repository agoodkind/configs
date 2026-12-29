# This file drops retired container 218 SMTP2GO user state from p8z68 without calling /users/smtp/remove so OpenTofu can delete container 218.

removed {
  from = module.base["seaweedfs-qa"].smtp2go_user.smtp["smtp2go"]

  lifecycle {
    destroy = false
  }
}

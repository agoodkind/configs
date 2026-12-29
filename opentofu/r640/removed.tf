# This file drops retired container 140 SMTP2GO user state from r640 without calling /users/smtp/remove so OpenTofu can delete container 140.

removed {
  from = module.base["seaweedfs-r640"].smtp2go_user.smtp["smtp2go"]

  lifecycle {
    destroy = false
  }
}

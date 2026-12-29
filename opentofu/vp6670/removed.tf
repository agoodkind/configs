# This file drops retired container 118 SMTP2GO user state from vp6670 without calling /users/smtp/remove so OpenTofu can delete container 118.

removed {
  from = module.base["seaweedfs"].smtp2go_user.smtp["smtp2go"]

  lifecycle {
    destroy = false
  }
}

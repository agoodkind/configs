# This file drops retired container 118 SMTP2GO user state from vp6670 without calling /users/smtp/remove so OpenTofu can delete container 118.

removed {
  from = smtp2go_user.retired_seaweedfs

  lifecycle {
    destroy = false
  }
}

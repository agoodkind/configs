# This file drops retired container 140 SMTP2GO user state from r640 without calling /users/smtp/remove so OpenTofu can delete container 140.

removed {
  from = smtp2go_user.retired_seaweedfs_r640

  lifecycle {
    destroy = false
  }
}

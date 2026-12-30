# This file drops retired Alertmanager SMTP2GO user state from kubernetes/tack-prod/collingwood without calling /users/smtp/remove.

removed {
  from = smtp2go_user.alertmanager

  lifecycle {
    destroy = false
  }
}

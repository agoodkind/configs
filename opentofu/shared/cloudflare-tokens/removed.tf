# This file drops legacy 1Password Cloudflare service token items from OpenTofu state without destroying existing 1Password records during OpenBao cutover.

removed {
  from = onepassword_item.service_token

  lifecycle {
    destroy = false
  }
}

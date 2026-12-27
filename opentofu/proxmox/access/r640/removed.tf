# This file drops legacy 1Password Proxmox token items from OpenTofu state without destroying existing 1Password records during OpenBao cutover.

removed {
  from = module.access.onepassword_item.token

  lifecycle {
    destroy = false
  }
}

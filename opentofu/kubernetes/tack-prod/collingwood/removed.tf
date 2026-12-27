# This file drops legacy 1Password Tack deployer token items from OpenTofu state without destroying existing 1Password records during OpenBao cutover.

removed {
  from = module.tack_cluster.onepassword_item.tack_deployer_token

  lifecycle {
    destroy = false
  }
}

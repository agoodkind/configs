# This file drops legacy 1Password tenant credential items from OpenTofu state without destroying existing 1Password records during OpenBao cutover.

removed {
  from = onepassword_item.tenant_deployer_token

  lifecycle {
    destroy = false
  }
}

removed {
  from = onepassword_item.tenant_cluster_ca

  lifecycle {
    destroy = false
  }
}

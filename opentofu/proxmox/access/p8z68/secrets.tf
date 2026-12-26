# This file reads bootstrap access token credentials that proxmox/access/p8z68 uses to authenticate as root@pam!opentofu-access.

locals {
  access_token_title = "access-api-token"
  token_format       = "%s=%s"
  endpoint_format    = "%s/"
}

ephemeral "onepassword_item" "proxmox_access_api_token" {
  vault = module.vault.id
  title = local.access_token_title
}

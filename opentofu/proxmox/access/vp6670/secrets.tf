# This file reads bootstrap access token credentials that proxmox/access/vp6670 uses to authenticate as root@pam!opentofu-access.

locals {
  access_token_title = "access-api-token"
  token_format       = "%s=%s"
}

ephemeral "onepassword_item" "proxmox_access_api_token" {
  vault = module.vault.id
  title = local.access_token_title
}

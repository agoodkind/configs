# This file reads bootstrap access token credentials from OpenBao that proxmox/access/p8z68 uses to authenticate as root@pam!opentofu-access.

locals {
  kv_prefix         = "proxmox_suburban_p8z68_1"
  access_token_path = "proxmox_suburban_p8z68_1/access-api-token"
  token_format      = "%s=%s"
  endpoint_format   = "%s/"
}

ephemeral "vault_kv_secret_v2" "proxmox_access_api_token" {
  mount = local.secrets_kv_mount
  name  = local.access_token_path
}

# This file reads bootstrap access token credentials from OpenBao that proxmox/access/vp6670 uses to authenticate as root@pam!opentofu-access.

locals {
  secret_prefix     = "proxmox_vp6670"
  access_token_path = "proxmox_vp6670/access-api-token"
  token_format      = "%s=%s"
}

ephemeral "vault_kv_secret_v2" "proxmox_access_api_token" {
  mount = local.secrets_kv_mount
  name  = local.access_token_path
}

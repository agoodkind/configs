# This file reads ephemeral Cloudflare master token-minting credentials from OpenBao without storing them in state.

locals {
  cloudflare_account_token_minter_path = "cloudflare_shared/account-token-minter"
}

# Only shared/cloudflare-tokens reads account-token-minter so individual service workspaces never receive broad Cloudflare account access.
ephemeral "vault_kv_secret_v2" "cloudflare_account_token_minter" {
  mount = local.secrets_kv_mount
  name  = local.cloudflare_account_token_minter_path
}

# This file reads ephemeral Cloudflare master token-minting credentials from cloudflare_shared without storing them in state.

locals {
  cloudflare_shared_vault_name = "cloudflare_shared"
}

data "onepassword_vault" "cloudflare_shared" {
  name = local.cloudflare_shared_vault_name
}

# Only shared/cloudflare-tokens reads account-token-minter so individual service workspaces never receive broad Cloudflare account access.
ephemeral "onepassword_item" "cloudflare_account_token_minter" {
  vault = data.onepassword_vault.cloudflare_shared.uuid
  title = "account-token-minter"
}

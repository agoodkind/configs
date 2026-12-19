# This file reads ephemeral Cloudflare master token-minting credentials from cloudflare_shared without storing them in state.

# Only shared/cloudflare-tokens reads account-token-minter so individual service workspaces never receive broad Cloudflare account access.
ephemeral "onepassword_item" "cloudflare_account_token_minter" {
  vault = module.vault_cloudflare_shared.id
  title = "account-token-minter"
}

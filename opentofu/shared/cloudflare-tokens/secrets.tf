# This file reads ephemeral Cloudflare token-minting credentials from cloudflare_shared without storing them in state.

ephemeral "onepassword_item" "cloudflare_account_token_minter" {
  vault = module.vault_cloudflare_shared.id
  title = "account-token-minter"
}

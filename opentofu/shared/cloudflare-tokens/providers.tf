# This file configures 1Password and Cloudflare providers that shared/cloudflare-tokens uses to mint scoped Cloudflare API tokens and store them in service vaults.

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare  = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
  }
}

provider "onepassword" {}

provider "cloudflare" {
  api_token = local.cloudflare_account_token_minter
}

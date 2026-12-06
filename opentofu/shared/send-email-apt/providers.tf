# This file configures Cloudflare and 1Password providers that shared/send-email-apt uses to manage DNS and Pages resources.

provider "onepassword" {}

ephemeral "onepassword_item" "cloudflare_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "api-token"
}

ephemeral "onepassword_item" "cloudflare_pages_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "pages-api-token"
}

provider "cloudflare" {
  alias     = "dns"
  api_token = ephemeral.onepassword_item.cloudflare_api_token.password
}

provider "cloudflare" {
  alias     = "pages"
  api_token = ephemeral.onepassword_item.cloudflare_pages_api_token.password
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare  = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
  }
}

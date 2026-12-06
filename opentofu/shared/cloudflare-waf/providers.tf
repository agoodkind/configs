# This file configures Cloudflare and 1Password providers that shared/cloudflare-waf uses to manage firewall rulesets.

provider "onepassword" {}

ephemeral "onepassword_item" "cloudflare_goodkind_io_waf_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "goodkind-io-waf-api-token"
}

provider "cloudflare" {
  api_token = ephemeral.onepassword_item.cloudflare_goodkind_io_waf_api_token.password
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare  = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
  }
}

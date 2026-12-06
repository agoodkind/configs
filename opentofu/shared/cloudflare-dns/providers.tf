# This file configures Cloudflare and 1Password providers that shared/cloudflare-dns uses to manage DNS zones, certificates, and tunnel lookups.

provider "onepassword" {}

ephemeral "onepassword_item" "cloudflare_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "api-token"
}

ephemeral "onepassword_item" "cloudflare_goodkind_io_certificates_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "goodkind-io-certificates-api-token"
}

ephemeral "onepassword_item" "cloudflare_silver_flare_dns_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "silver-flare-dns-api-token"
}

ephemeral "onepassword_item" "cloudflare_tack_dns_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "tack-dns-api-token"
}

ephemeral "onepassword_item" "cloudflare_tunnel_api_token" {
  vault = module.contracts.onepassword_vaults["cloudflare-shared"]
  title = "tunnel-api-token"
}

provider "cloudflare" {
  api_token = ephemeral.onepassword_item.cloudflare_api_token.password
}

provider "cloudflare" {
  alias     = "certificates"
  api_token = ephemeral.onepassword_item.cloudflare_goodkind_io_certificates_api_token.password
}

provider "cloudflare" {
  alias     = "dns"
  api_token = ephemeral.onepassword_item.cloudflare_api_token.password
}

provider "cloudflare" {
  alias     = "dns_silver"
  api_token = ephemeral.onepassword_item.cloudflare_silver_flare_dns_api_token.password
}

provider "cloudflare" {
  alias     = "dns_tack"
  api_token = ephemeral.onepassword_item.cloudflare_tack_dns_api_token.password
}

provider "cloudflare" {
  alias     = "tunnels"
  api_token = ephemeral.onepassword_item.cloudflare_tunnel_api_token.password
}

terraform {
  required_version = ">= 1.11"
  required_providers {
    cloudflare  = { source = "cloudflare/cloudflare", version = ">= 5.0.0" }
    onepassword = { source = "1Password/onepassword", version = ">= 3.5.0" }
  }
}

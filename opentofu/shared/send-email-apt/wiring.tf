# This file wires shared contracts and Cloudflare vault references that shared/send-email-apt uses to manage Pages and DNS records.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vault_cloudflare_shared" {
  source = "../../modules/contracts/vaults/cloudflare_shared"
}

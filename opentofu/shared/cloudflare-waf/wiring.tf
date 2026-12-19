# This file wires shared contracts and Cloudflare vault references that shared/cloudflare-waf uses to configure firewall rulesets.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "vault_cloudflare_shared" {
  source = "../../modules/contracts/vaults/cloudflare_shared"
}

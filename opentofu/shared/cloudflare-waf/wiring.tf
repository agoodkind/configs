# This file wires shared contracts and Cloudflare vault references that shared/cloudflare-waf uses to configure firewall rulesets.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  zone_id                  = module.contracts.cloudflare_zones.goodkind_io.id
  secrets_kv_mount         = module.secrets_contracts.kv_mount
  vault_role_id            = trimspace(var.vault_role_id)
  vault_secret_id          = trimspace(var.vault_secret_id)
  cloudflare_waf_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_goodkind_io_waf_api_token.data.value))
  openbao_api_expression = format(
    local.openbao_api_expression_format,
    module.secrets_contracts.hostname,
    local.openbao_api_path_prefix,
  )
}

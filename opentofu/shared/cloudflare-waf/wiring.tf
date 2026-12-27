# This file wires shared contracts, Cloudflare vault references, and derived WAF expressions that shared/cloudflare-waf uses to configure firewall rulesets.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "terrakube_contracts" {
  source      = "../../modules/contracts/terrakube"
  root_domain = module.contracts.root_domain
}

module "onepassword_connect_contracts" {
  source      = "../../modules/contracts/onepassword-connect"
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

  connect_exact_conditions = [
    for path in local.connect_exact_paths :
    format(local.connect_exact_format, path)
  ]

  connect_path_match = join(
    local.connect_condition_join,
    concat(
      local.connect_exact_conditions,
      [format(local.connect_prefix_format, local.connect_api_prefix)],
    ),
  )

  connect_expression = format(
    local.connect_expression_format,
    module.onepassword_connect_contracts.hostname,
    local.connect_path_match,
  )
}

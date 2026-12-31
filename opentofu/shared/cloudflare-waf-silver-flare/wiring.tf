# OpenTofu builds broker firewall expressions from GitHub webhook networks and zone settings.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  vault_role_id    = trimspace(var.vault_role_id)
  vault_secret_id  = trimspace(var.vault_secret_id)
  secrets_kv_mount = module.secrets_contracts.kv_mount
  waf_token        = trimspace(tostring(ephemeral.vault_kv_secret_v2.waf.data.value))

  zone          = module.contracts.cloudflare_zones.silver_flare_com
  broker_host   = format(local.broker_host_format, local.zone.domain)
  hook_networks = join(local.network_separator, sort(distinct(data.github_ip_ranges.github.hooks)))
  webhook_rule  = format(local.webhook_format, local.broker_host, local.hook_networks)

  cache_rpc_match = format(
    local.cache_rpc_format,
    join(local.or_separator, [
      for prefix in local.cache_rpc_prefixes : format(local.prefix_match_format, prefix)
    ]),
  )
  telemetry_match = format(
    local.telemetry_format,
    join(local.or_separator, local.telemetry_routes),
    join(local.and_separator, local.bearer_checks),
  )
  path_rule = format(
    local.path_format,
    local.broker_host,
    local.exact_path_match,
    local.cache_rpc_match,
    local.telemetry_match,
  )
}

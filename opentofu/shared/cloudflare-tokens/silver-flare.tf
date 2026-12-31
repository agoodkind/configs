# Cloudflare issues a zone credential for broker firewall updates in Terrakube.

locals {
  waf_read_permission_name  = "Zone WAF Read"
  waf_write_permission_name = "Zone WAF Write"
}

data "cloudflare_account_api_token_permission_groups_list" "waf_read" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.waf_read_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "waf_write" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.waf_write_permission_name_encoded
}

resource "cloudflare_account_token" "silver_flare_waf" {
  account_id = module.contracts.cloudflare_account_id
  name       = "configs-silver-flare-waf"

  policies = [
    {
      effect            = local.token_policy_effect
      permission_groups = local.waf_permission_groups
      resources         = local.silver_flare_policy_resources
    },
  ]
}

resource "vault_kv_secret_v2" "silver_flare_waf" {
  mount                = local.secrets_kv_mount
  name                 = "silver_flare_waf/api-token"
  data_json_wo         = local.silver_flare_waf_payload
  data_json_wo_version = 1
}

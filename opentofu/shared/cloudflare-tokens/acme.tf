# Each cluster opts into a separate Cloudflare token for DNS validation.

locals {
  acme_token_glob           = "kubernetes/*/*/cloudflare-acme.json"
  acme_token_name_format    = "configs-%s"
  acme_token_item           = "dns-token"
  zone_read_permission_name = "Zone Read"
}

data "cloudflare_account_api_token_permission_groups_list" "zone_read" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.zone_read_permission_name_encoded
}

resource "cloudflare_account_token" "acme" {
  for_each = local.acme_tokens

  account_id = module.contracts.cloudflare_account_id
  name       = each.value.name

  policies = [{
    effect            = local.token_policy_effect
    permission_groups = local.acme_permissions
    resources         = local.zone_policy_resources
  }]
}

resource "vault_kv_secret_v2" "acme" {
  for_each = local.acme_tokens

  mount                = local.secrets_kv_mount
  name                 = each.value.secret_path
  data_json_wo         = lookup(local.acme_payloads, each.key, local.lookup_default)
  data_json_wo_version = local.default_token_version
}

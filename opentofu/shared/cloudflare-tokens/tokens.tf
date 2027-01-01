# This file declares scoped Cloudflare service API tokens and OpenBao KV secrets minted by shared/cloudflare-tokens for service workspaces.

# Only shared/cloudflare-tokens reads master key account-token-minter.
# Narrow exception: this workspace's OpenBao AppRole receives write access to target service prefixes solely to save minted Cloudflare keys so adding Cloudflare resources to existing services requires zero manual secret handling.
# Services opt in by adding cloudflare-token.json inside their own workspace directory. Bump a service version in service_token_version_overrides here only when rotating its token.
locals {
  service_token_root_relative      = "../.."
  service_token_glob               = "*/**/cloudflare-token.json"
  service_token_path_format        = "%s/%s"
  tunnel_write_permission_name     = "Cloudflare Tunnel Write"
  tunnel_read_permission_name      = "Cloudflare Tunnel Read"
  dns_write_permission_name        = "DNS Write"
  dns_read_permission_name         = "DNS Read"
  ssl_write_permission_name        = "SSL and Certificates Write"
  ssl_read_permission_name         = "SSL and Certificates Read"
  r2_storage_write_permission_name = "Workers R2 Storage Write"
  r2_storage_read_permission_name  = "Workers R2 Storage Read"
  r2_item_write_permission_name    = "Workers R2 Storage Bucket Item Write"
  r2_item_read_permission_name     = "Workers R2 Storage Bucket Item Read"
  token_policy_effect              = "allow"
  account_resource_scope_format    = "com.cloudflare.api.account.%s"
  zone_resource_scope_format       = "com.cloudflare.api.account.zone.%s"
  r2_bucket_resource_scope_format  = "com.cloudflare.edge.r2.bucket.%s_default_%s"
  resource_scope_wildcard          = "*"
  service_token_name_format        = "configs-%s-cloudflare"
  cloudflare_r2_token_name         = "configs-cloudflare-r2"
  cloudflare_r2_secret_path        = "cloudflare_r2/api-token"
  cloudflare_r2_key_version        = 1
  codex_sccache_bucket_name        = "codex-sccache"
  codex_sccache_token_name         = "codex-sccache-r2"
  codex_test_sccache_token_name    = "codex-test-sccache-r2"
  codex_test_sccache_secret_path   = "codex_test_sccache/r2-credentials"
  codex_test_sccache_key_version   = 1
  goodkind_apt_bucket_name         = "goodkind-apt"
  goodkind_apt_token_name          = "goodkind-apt-r2"
  goodkind_apt_secret_path         = "goodkind_apt/r2-credentials"
  goodkind_apt_key_version         = 1
  service_key_separator            = "_"
  token_name_separator             = "-"
  service_token_item_title         = "cloudflare-service-api-token"
  default_token_version            = 1
  service_token_version_overrides  = {}
  lookup_default                   = null
}

data "cloudflare_account_api_token_permission_groups_list" "tunnel_write" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.tunnel_write_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "tunnel_read" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.tunnel_read_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "dns_write" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.dns_write_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "dns_read" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.dns_read_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "ssl_write" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.ssl_write_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "ssl_read" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.ssl_read_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "r2_item_write" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.r2_item_write_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "r2_item_read" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.r2_item_read_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "r2_storage_write" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.r2_storage_write_permission_name_encoded
}

data "cloudflare_account_api_token_permission_groups_list" "r2_storage_read" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.r2_storage_read_permission_name_encoded
}

resource "cloudflare_account_token" "service" {
  for_each = local.service_tokens

  account_id = module.contracts.cloudflare_account_id
  name       = each.value.name

  policies = [
    {
      effect            = local.token_policy_effect
      permission_groups = local.tunnel_permission_groups
      resources         = local.account_policy_resources
    },
    {
      effect            = local.token_policy_effect
      permission_groups = local.zone_permission_groups
      resources         = local.zone_policy_resources
    },
  ]
}

resource "vault_kv_secret_v2" "service_token" {
  for_each = local.service_tokens

  mount                = local.secrets_kv_mount
  name                 = each.value.secret_path
  data_json_wo         = lookup(local.service_token_payloads, each.key, local.lookup_default)
  data_json_wo_version = each.value.token_version
}

resource "cloudflare_account_token" "codex_sccache_r2" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.codex_sccache_token_name

  policies = [
    {
      effect            = local.token_policy_effect
      permission_groups = local.r2_item_permission_groups
      resources         = local.codex_sccache_bucket_policy_resources
    },
  ]
}

resource "cloudflare_account_token" "codex_test_sccache_r2" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.codex_test_sccache_token_name

  policies = [
    {
      effect            = local.token_policy_effect
      permission_groups = local.r2_item_permission_groups
      resources         = local.codex_test_sccache_bucket_policy_resources
    },
  ]
}

resource "vault_kv_secret_v2" "codex_test_sccache_r2" {
  mount                = local.secrets_kv_mount
  name                 = local.codex_test_sccache_secret_path
  data_json_wo         = local.codex_test_sccache_credentials
  data_json_wo_version = local.codex_test_sccache_key_version
}

resource "cloudflare_account_token" "cloudflare_r2" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.cloudflare_r2_token_name

  policies = [
    {
      effect            = local.token_policy_effect
      permission_groups = local.r2_storage_permission_groups
      resources         = local.account_policy_resources
    },
  ]
}

resource "vault_kv_secret_v2" "cloudflare_r2" {
  mount                = local.secrets_kv_mount
  name                 = local.cloudflare_r2_secret_path
  data_json_wo         = local.cloudflare_r2_payload
  data_json_wo_version = local.cloudflare_r2_key_version
}

resource "cloudflare_account_token" "goodkind_apt_r2" {
  account_id = module.contracts.cloudflare_account_id
  name       = local.goodkind_apt_token_name

  policies = [
    {
      effect            = local.token_policy_effect
      permission_groups = local.r2_item_permission_groups
      resources         = local.goodkind_apt_bucket_policy_resources
    },
  ]
}

resource "vault_kv_secret_v2" "goodkind_apt_r2" {
  mount                = local.secrets_kv_mount
  name                 = local.goodkind_apt_secret_path
  data_json_wo         = local.goodkind_apt_credentials
  data_json_wo_version = local.goodkind_apt_key_version
}

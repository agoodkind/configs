# This file declares scoped Cloudflare service API tokens and 1Password items minted by shared/cloudflare-tokens for service workspaces.

# Only shared/cloudflare-tokens reads master key account-token-minter.
# Narrow exception: this workspace's Connect token receives write access to all service vaults solely to save minted Cloudflare keys so adding Cloudflare resources to existing services never requires Touch ID.
# Services opt in by adding cloudflare-token.json inside their own workspace directory. Bump a service version in service_token_version_overrides here only when rotating its token.
locals {
  service_token_root_relative     = "../.."
  service_token_glob              = "*/**/cloudflare-token.json"
  service_token_path_format       = "%s/%s"
  tunnel_write_permission_name    = "Cloudflare Tunnel Write"
  tunnel_read_permission_name     = "Cloudflare Tunnel Read"
  dns_write_permission_name       = "DNS Write"
  dns_read_permission_name        = "DNS Read"
  ssl_write_permission_name       = "SSL and Certificates Write"
  ssl_read_permission_name        = "SSL and Certificates Read"
  token_policy_effect             = "allow"
  account_resource_scope_format   = "com.cloudflare.api.account.%s"
  zone_resource_scope_format      = "com.cloudflare.api.account.zone.%s"
  resource_scope_wildcard         = "*"
  service_token_name_format       = "configs-%s-cloudflare"
  service_key_separator           = "_"
  token_name_separator            = "-"
  onepassword_item_title          = "cloudflare-service-api-token"
  default_token_version           = 1
  service_token_version_overrides = {}
}

data "onepassword_vault" "target" {
  for_each = local.service_token_vault_names
  name     = each.value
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

data "cloudflare_account_tokens" "inventory" {
  account_id = module.contracts.cloudflare_account_id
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

resource "onepassword_item" "service_token" {
  for_each = local.service_tokens

  vault               = lookup(local.service_token_vault_ids, each.key, null)
  title               = local.onepassword_item_title
  category            = "password"
  password_wo         = lookup(local.service_token_values, each.key, null)
  password_wo_version = each.value.token_version
}

# This file declares scoped Cloudflare Tunnel API tokens and 1Password items minted by shared/cloudflare-tokens for service workspaces.

# Only shared/cloudflare-tokens reads master key account-token-minter.
# Narrow exception: this workspace's Connect token receives write access to all service vaults solely to save minted Cloudflare keys so adding tunnels to existing services never requires Touch ID.
# Add a new service in services.tf. Bump a service version in tunnel_token_version_overrides here only when rotating its token.
locals {
  tunnel_write_permission_name   = "Cloudflare Tunnel Write"
  tunnel_read_permission_name    = "Cloudflare Tunnel Read"
  token_policy_effect            = "allow"
  account_resource_scope_format  = "com.cloudflare.api.account.%s"
  account_resource_wildcard      = "*"
  tunnel_token_name_format       = "configs-%s-tunnel"
  service_key_separator          = "_"
  token_name_separator           = "-"
  onepassword_item_title         = "cloudflare-tunnel-api-token"
  default_token_version          = 1
  tunnel_token_version_overrides = {}
}

data "onepassword_vault" "target" {
  for_each = local.tunnel_token_vault_names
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

resource "cloudflare_account_token" "tunnel" {
  for_each = local.tunnel_tokens

  account_id = module.contracts.cloudflare_account_id
  name       = each.value.name

  policies = [{
    effect            = local.token_policy_effect
    permission_groups = local.tunnel_permission_groups
    resources         = local.tunnel_policy_resources
  }]
}

resource "onepassword_item" "tunnel_token" {
  for_each = local.tunnel_tokens

  vault               = lookup(local.tunnel_token_vault_ids, each.key, null)
  title               = local.onepassword_item_title
  category            = "password"
  password_wo         = lookup(local.tunnel_token_values, each.key, null)
  password_wo_version = each.value.token_version
}

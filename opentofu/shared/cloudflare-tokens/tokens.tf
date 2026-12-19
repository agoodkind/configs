# This file declares scoped Cloudflare Tunnel API tokens and their 1Password items for individual service workspaces.

locals {
  tunnel_write_permission_name  = "Cloudflare Tunnel Write"
  tunnel_read_permission_name   = "Cloudflare Tunnel Read"
  token_policy_effect           = "allow"
  account_resource_scope_format = "com.cloudflare.api.account.%s"
  account_resource_wildcard     = "*"
  onepassword_item_title        = "cloudflare-tunnel-api-token"

  tunnel_tokens = {
    onepassword_connect = {
      name          = "configs-onepassword-connect-tunnel"
      token_version = 1
    }
    terrakube_service = {
      name          = "configs-terrakube-service-tunnel"
      token_version = 1
    }
    tack_prod = {
      name          = "configs-tack-prod-tunnel"
      token_version = 1
    }
    tack_qa = {
      name          = "configs-tack-qa-tunnel"
      token_version = 1
    }
  }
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

  vault               = lookup(local.tunnel_token_vaults, each.key, null)
  title               = local.onepassword_item_title
  category            = "password"
  password_wo         = lookup(local.tunnel_token_values, each.key, null)
  password_wo_version = each.value.token_version
}

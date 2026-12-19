# This file wires global contracts, token-minter vault module, and derived token inputs for shared/cloudflare-tokens.

module "contracts" {
  source = "../../modules/contracts/global"
}

# Only shared/cloudflare-tokens reads account-token-minter from cloudflare_shared.
module "vault_cloudflare_shared" {
  source = "../../modules/contracts/vaults/cloudflare_shared"
}

locals {
  tunnel_tokens = {
    for service, vault_name in local.tunnel_token_vault_names :
    service => {
      name          = format(local.tunnel_token_name_format, replace(service, local.service_key_separator, local.token_name_separator))
      vault_name    = vault_name
      token_version = lookup(local.tunnel_token_version_overrides, service, local.default_token_version)
    }
  }

  tunnel_token_vault_ids = {
    for service, vault in data.onepassword_vault.target :
    service => vault.uuid
  }

  cloudflare_account_token_minter      = trimspace(ephemeral.onepassword_item.cloudflare_account_token_minter.password)
  tunnel_write_permission_name_encoded = urlencode(local.tunnel_write_permission_name)
  tunnel_read_permission_name_encoded  = urlencode(local.tunnel_read_permission_name)

  tunnel_permission_groups = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.tunnel_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.tunnel_read.result).id },
  ]

  tunnel_policy_resources = jsonencode({
    (format(local.account_resource_scope_format, module.contracts.cloudflare_account_id)) = local.account_resource_wildcard
  })

  tunnel_token_values = {
    for service, token in cloudflare_account_token.tunnel :
    service => token.value
  }
}

# This file wires global contracts and derived token inputs for shared/cloudflare-tokens.

module "contracts" {
  source = "../../modules/contracts/global"
}

locals {
  service_token_root  = format(local.service_token_path_format, path.module, local.service_token_root_relative)
  service_token_files = fileset(local.service_token_root, local.service_token_glob)

  service_token_configs = {
    for rel_path in local.service_token_files :
    rel_path => jsondecode(file(format(local.service_token_path_format, local.service_token_root, rel_path)))
  }

  service_token_vault_names = {
    for config in values(local.service_token_configs) :
    config.service => config.vault
  }

  service_tokens = {
    for service, vault_name in local.service_token_vault_names :
    service => {
      name          = format(local.service_token_name_format, replace(service, local.service_key_separator, local.token_name_separator))
      vault_name    = vault_name
      token_version = lookup(local.service_token_version_overrides, service, local.default_token_version)
    }
  }

  service_token_vault_ids = {
    for service, vault in data.onepassword_vault.target :
    service => vault.uuid
  }

  cloudflare_account_token_minter      = trimspace(ephemeral.onepassword_item.cloudflare_account_token_minter.password)
  tunnel_write_permission_name_encoded = urlencode(local.tunnel_write_permission_name)
  tunnel_read_permission_name_encoded  = urlencode(local.tunnel_read_permission_name)
  dns_write_permission_name_encoded    = urlencode(local.dns_write_permission_name)
  dns_read_permission_name_encoded     = urlencode(local.dns_read_permission_name)
  ssl_write_permission_name_encoded    = urlencode(local.ssl_write_permission_name)
  ssl_read_permission_name_encoded     = urlencode(local.ssl_read_permission_name)

  tunnel_permission_groups = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.tunnel_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.tunnel_read.result).id },
  ]

  zone_permission_groups = [
    { id = one(data.cloudflare_account_api_token_permission_groups_list.dns_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.dns_read.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.ssl_write.result).id },
    { id = one(data.cloudflare_account_api_token_permission_groups_list.ssl_read.result).id },
  ]

  account_policy_resources = jsonencode({
    (format(local.account_resource_scope_format, module.contracts.cloudflare_account_id)) = local.resource_scope_wildcard
  })

  zone_policy_resources = jsonencode({
    (format(local.zone_resource_scope_format, module.contracts.cloudflare_zones.goodkind_io.id)) = local.resource_scope_wildcard
  })

  service_token_values = {
    for service, token in cloudflare_account_token.service :
    service => token.value
  }

  account_tokens_inventory = [
    for token in data.cloudflare_account_tokens.inventory.result : {
      id           = token.id
      name         = token.name
      status       = token.status
      issued_on    = token.issued_on
      expires_on   = token.expires_on
      last_used_on = token.last_used_on
    }
  ]
}

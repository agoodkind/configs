# This file wires global contracts, service vault leaf modules, and derived token inputs for shared/cloudflare-tokens.

module "contracts" {
  source = "../../modules/contracts/global"
}

# Only shared/cloudflare-tokens reads account-token-minter from cloudflare_shared.
module "vault_cloudflare_shared" {
  source = "../../modules/contracts/vaults/cloudflare_shared"
}

# Service vault imports and tunnel_token_vaults stay together here so adding a service requires editing only wiring.tf.
module "vault_connect_service" {
  source = "../../modules/contracts/vaults/connect_service"
}

module "vault_terrakube" {
  source = "../../modules/contracts/vaults/terrakube"
}

module "vault_tack_prod" {
  source = "../../modules/contracts/vaults/tack_prod"
}

module "vault_tack_qa" {
  source = "../../modules/contracts/vaults/tack_qa"
}

locals {
  tunnel_token_vaults = {
    onepassword_connect = module.vault_connect_service.id
    terrakube_service   = module.vault_terrakube.id
    tack_prod           = module.vault_tack_prod.id
    tack_qa             = module.vault_tack_qa.id
  }

  tunnel_tokens = {
    for service, vault_id in local.tunnel_token_vaults :
    service => {
      name          = format(local.tunnel_token_name_format, replace(service, local.service_key_separator, local.token_name_separator))
      vault_id      = vault_id
      token_version = lookup(local.tunnel_token_version_overrides, service, local.default_token_version)
    }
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

# This file wires shared contracts, service vault leaf modules, and derived token policies for shared/cloudflare-tokens.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "vault_cloudflare_shared" {
  source = "../../modules/contracts/vaults/cloudflare_shared"
}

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

  tunnel_token_vaults = {
    onepassword_connect = module.vault_connect_service.id
    terrakube_service   = module.vault_terrakube.id
    tack_prod           = module.vault_tack_prod.id
    tack_qa             = module.vault_tack_qa.id
  }

  tunnel_token_values = {
    for service, token in cloudflare_account_token.tunnel :
    service => token.value
  }
}

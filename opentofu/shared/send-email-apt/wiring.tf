# This file wires shared contracts and OpenBao secret reads that shared/send-email-apt uses to manage Pages and DNS records.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

locals {
  secrets_kv_mount           = module.secrets_contracts.kv_mount
  vault_role_id              = trimspace(var.vault_role_id)
  vault_secret_id            = trimspace(var.vault_secret_id)
  cloudflare_api_token       = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_api_token.data.value))
  cloudflare_pages_api_token = trimspace(tostring(ephemeral.vault_kv_secret_v2.cloudflare_pages_api_token.data.value))
}

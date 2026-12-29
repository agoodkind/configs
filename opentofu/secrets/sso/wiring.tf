# This file wires shared contracts, trimmed AppRole credentials, and Cloudflare OIDC client settings that secrets/sso passes to Vault resources.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "sso_contracts" {
  source = "../../modules/contracts/sso-oidc"
}

locals {
  kv_mount           = module.secrets_contracts.kv_mount
  vault_role_id      = trimspace(var.vault_role_id)
  vault_secret_id    = trimspace(var.vault_secret_id)
  oidc_discovery_url = trimspace(tostring(data.vault_kv_secret_v2.cloudflare_oidc_client.data.issuer_url))
  oidc_client_id     = trimspace(tostring(data.vault_kv_secret_v2.cloudflare_oidc_client.data.client_id))
  oidc_client_secret = trimspace(tostring(data.vault_kv_secret_v2.cloudflare_oidc_client.data.client_secret))
  admin_group        = module.sso_contracts.admin_group

  oidc_redirect_uris = [
    format(local.oidc_ui_callback_format, module.secrets_contracts.hostname),
    local.oidc_cli_callback,
  ]
}

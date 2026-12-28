# This file derives token ID, secret path, secret payload, and flattened token ACL maps that proxmox/access resources consume.

locals {
  token_ids = {
    for token_key, token in proxmox_user_token.token :
    token_key => token.id
  }

  token_secret_paths = {
    for token_key, token_cfg in var.tokens :
    token_key => format(local.secret_path_format, var.secret_prefix, token_cfg.item_title)
  }

  token_secret_payloads = {
    for token_key, token in proxmox_user_token.token :
    token_key => jsonencode({ value = token.value })
  }

  token_acls = merge([
    for token_key, token_cfg in var.tokens : {
      for acl_key, acl in token_cfg.acls :
      format(local.token_acl_key_format, token_key, acl_key) => {
        token_key = token_key
        path      = acl.path
        role_id   = acl.role_id
        propagate = acl.propagate
      }
    }
  ]...)

  oidc_enabled_set   = toset(compact([var.oidc_admin_email]))
  oidc_secret_path   = format(local.secret_path_format, var.secret_prefix, local.oidc_secret_name)
  oidc_admin_user_id = format(local.oidc_user_id_format, coalesce(var.oidc_admin_email, local.oidc_realm_name), local.oidc_realm_name)

  oidc_issuer_url = one([
    for secret in values(data.vault_kv_secret_v2.oidc_client) :
    trimspace(tostring(secret.data.issuer_url))
  ])

  oidc_client_id = one([
    for secret in values(data.vault_kv_secret_v2.oidc_client) :
    trimspace(tostring(secret.data.client_id))
  ])

  oidc_client_secret = one([
    for secret in values(ephemeral.vault_kv_secret_v2.oidc_client) :
    trimspace(tostring(secret.data.client_secret))
  ])
}

output "user_id" {
  value = proxmox_virtual_environment_user.automation.user_id
}

output "token_ids" {
  value = local.token_ids
}

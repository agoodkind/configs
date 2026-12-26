# This file derives token ID, token value, and flattened token ACL maps that proxmox/access resources consume.

locals {
  token_ids = {
    for token_key, token in proxmox_user_token.token :
    token_key => token.id
  }

  token_values = {
    for token_key, token in proxmox_user_token.token :
    token_key => token.value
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
}

output "user_id" {
  value = proxmox_virtual_environment_user.automation.user_id
}

output "token_ids" {
  value = local.token_ids
}

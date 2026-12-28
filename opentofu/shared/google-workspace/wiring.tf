# This file wires shared contracts and OpenBao secret reads that shared/google-workspace uses to manage Cloud Identity groups.

module "contracts" {
  source = "../../modules/contracts/global"
}

module "secrets_contracts" {
  source      = "../../modules/contracts/secrets"
  root_domain = module.contracts.root_domain
}

module "sso_contracts" {
  source = "../../modules/contracts/sso"
}

locals {
  secrets_kv_mount            = module.secrets_contracts.kv_mount
  vault_role_id               = trimspace(var.vault_role_id)
  vault_secret_id             = trimspace(var.vault_secret_id)
  google_service_account_json = trimspace(tostring(ephemeral.vault_kv_secret_v2.google_service_account.data.value))
  google_workspace_parent     = format(local.customer_parent_format, local.google_workspace_customer_id)
  admin_group_email           = module.sso_contracts.admin_group
  admin_group_member_set      = toset(local.admin_group_members)
}

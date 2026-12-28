# This file declares Cloudflare Access OpenID Connect realm, admin user, and Administrator ACL resources that proxmox/access module manages for one hypervisor.

locals {
  oidc_realm_name      = "cloudflare"
  oidc_realm_comment   = "Cloudflare Access (Google Workspace)"
  oidc_secret_name     = "oidc-client"
  oidc_secret_version  = 1
  oidc_username_claim  = "email"
  oidc_scopes          = "openid email profile"
  oidc_autocreate      = true
  oidc_default_realm   = false
  oidc_admin_path      = "/"
  oidc_admin_role_id   = "Administrator"
  oidc_admin_propagate = true
  oidc_admin_comment   = "Cloudflare Access SSO administrator"
  oidc_user_id_format  = "%s@%s"
}

data "vault_kv_secret_v2" "oidc_client" {
  for_each = local.oidc_enabled_set

  mount = var.secrets_kv_mount
  name  = local.oidc_secret_path
}

ephemeral "vault_kv_secret_v2" "oidc_client" {
  for_each = local.oidc_enabled_set

  mount = var.secrets_kv_mount
  name  = local.oidc_secret_path
}

resource "proxmox_realm_openid" "cloudflare" {
  for_each = local.oidc_enabled_set

  realm                 = local.oidc_realm_name
  comment               = local.oidc_realm_comment
  issuer_url            = local.oidc_issuer_url
  client_id             = local.oidc_client_id
  client_key_wo         = local.oidc_client_secret
  client_key_wo_version = local.oidc_secret_version
  username_claim        = local.oidc_username_claim
  scopes                = local.oidc_scopes
  autocreate            = local.oidc_autocreate
  default               = local.oidc_default_realm
}

resource "proxmox_virtual_environment_user" "oidc_admin" {
  for_each = local.oidc_enabled_set

  user_id = local.oidc_admin_user_id
  email   = each.key
  comment = local.oidc_admin_comment
  enabled = true

  depends_on = [proxmox_realm_openid.cloudflare]
}

resource "proxmox_acl" "oidc_admin" {
  for_each = local.oidc_enabled_set

  user_id   = local.oidc_admin_user_id
  path      = local.oidc_admin_path
  role_id   = local.oidc_admin_role_id
  propagate = local.oidc_admin_propagate

  depends_on = [proxmox_virtual_environment_user.oidc_admin]
}
